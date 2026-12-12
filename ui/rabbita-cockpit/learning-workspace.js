import { mountLearningExperiments, readLearningRegistry, savedCandidate } from './learning-experiments.js'
import { mountLearningReplay } from './learning-replay.js'
import { inspectResults, filterExperiments, motionGroup } from './results-data.js'
import { experimentsForRobot, RECORDED_ROBOT } from './robot-context.js'

const escape = value => String(value).replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c])
const number = (value, digits = 3) => Number.isFinite(value) ? value.toFixed(digits) : '未记录'
const titles = {
  'reference-joint-initialization': '参考动作 · 关节初始化',
  'reference-feedforward-initialization': '参考动作 · 前馈初始化',
  'supermimic-aligned-smoke': 'SuperMimic · 对齐验证',
  'supermimic-smc-protocol-check': 'SuperMimic · SMC 协议验证',
}
const archiveHelp = '<p>Open a research RoboBook with G1 experiments, then refresh.</p><a class="lw-overview-link" href="./results.html?robot=g1-simulation&amp;archive=1">View archived G1 example</a>'
const emptyRegistry = `<div class="lw-empty"><h3>No G1 experiments in this RoboBook</h3>${archiveHelp}</div>`

// Operate checks the registry only. Load trial data and the 3D viewer on demand
// once their tab opens, then verify the saved position against the evidence.
export async function validateG1View(view, hostUrl = '', fetchImpl = globalThis.fetch.bind(globalThis)) {
  const name = view.experimentId
  try {
    const registry = await readLearningRegistry(hostUrl, fetchImpl)
    const records = experimentsForRobot(registry, RECORDED_ROBOT).filter(value => value.experiment_id === name)
    if (records.length !== 1 || (view.seed != null && !savedCandidate(records[0], view)) ||
        (view.clipId && !registry.replay_experiment_ids?.includes(name))) return { status: 'missing', name }
    return { status: 'ready', name }
  } catch {
    return { status: 'error', name }
  }
}

// A persistent DOM island: Rabbita owns navigation; these controllers retain
// the selected trial, chart cursor, camera and playback time between tabs.
export function mountLearningWorkspace({ app, parking, hostUrl = '', fetchImpl = globalThis.fetch.bind(globalThis), loadViewer }) {
  const document = app.ownerDocument
  const window = document.defaultView
  const root = document.createElement('section')
  root.id = 'learning-workspace'
  root.innerHTML = `
    <div class="lw-context"><label for="lw-experiment">当前实验</label><select id="lw-experiment" disabled><option>正在读取本地实验…</option></select><button id="lw-refresh" class="icon-action" type="button" title="刷新实验" aria-label="刷新实验"><span class="robo-glyph glyph-refresh" aria-hidden="true"></span></button></div>
    <p id="lw-status" class="lw-status" role="status" aria-live="polite"></p>
    <section id="lw-experiments"><div class="lw-filters"><label><span class="visually-hidden">搜索实验</span><input id="lw-search" type="search" placeholder="搜索实验…"></label><label><span class="visually-hidden">Experiment type</span><select id="lw-filter"><option value="">全部实验</option><option value="replay">含 3D 回放</option><option value="full">完整动作评测</option><option value="pass">含达标候选</option><option value="failed">Unqualified candidates</option></select></label><span id="lw-count" role="status"></span></div><div id="lw-cards" class="lw-cards"></div></section>
    <section id="lw-results" hidden><div id="lw-candidates" class="lw-candidates"></div><div id="lw-full" hidden></div><a class="lw-overview-link" href="./results.html?robot=g1-simulation">Results overview <span aria-hidden="true">↗</span></a></section>
    <section id="lw-replay" hidden><div id="lw-replay-empty" class="lw-empty" hidden><span class="robo-glyph glyph-history" aria-hidden="true"></span><h3>暂无 3D 记录</h3><div id="lw-replay-help" hidden>${archiveHelp}</div><button id="lw-show-recordings" type="button" class="lw-primary">选择含回放的实验 <span aria-hidden="true">→</span></button></div><div id="lw-player"></div></section>`
  parking.append(root)
  const el = id => root.querySelector(`#lw-${id}`)
  const shared = { embedded: true, hostUrl, fetchImpl, robotId: RECORDED_ROBOT }
  const candidates = mountLearningExperiments({ root: el('candidates'), ...shared, onTrial: remember })
  const replay = mountLearningReplay({ root: el('player'), ...shared, loadViewer, onClip: remember })
  const context = root.querySelector('.lw-context')
  let experiments = [], replayIds = [], selectedId = '', section = '', visible = false, loaded = false
  let pendingSection = ''
  let refreshing = false, resultsPackage, resultRequest, resultGeneration = 0, pending = Promise.resolve()
  const requested = new URLSearchParams(window.location.search)
  // A copied URL is an explicit request. Reloading an entry we wrote should
  // offer the saved view in Operate instead of jumping into an old experiment.
  let opening = !window.history.state?.moonroboView && requested.get('experiment') ? {
    experimentId: requested.get('experiment'),
    section: ['results', 'replay'].includes(requested.get('view')) ? requested.get('view') : 'experiments',
  } : undefined
  let view, restoreTrial = false, disposed = false
  let layoutFrame = 0, observedHeader, observedTabs
  function remember(position) {
    if (!selectedId || disposed || refreshing || opening) return
    Object.assign(view, position)
    if (visible) window.dispatchEvent(new window.CustomEvent('moonrobo:view-changed', {
      detail: { ...view, kind: 'g1', section },
    }))
  }
  function fitFirstScreen() {
    if (layoutFrame) return
    layoutFrame = window.requestAnimationFrame(() => {
      layoutFrame = 0
      const header = document.querySelector('.cockpit-header')
      if (header) document.documentElement.style.setProperty('--cockpit-header-edge', `${Math.ceil(header.getBoundingClientRect().height + 16)}px`)
      if (!visible || section !== 'replay') return
      const stage = root.querySelector('.lr-stage'), dock = root.querySelector('.lr-dock')
      if (!stage?.getBoundingClientRect().height || !dock?.getBoundingClientRect().height) return
      // Size the picture from the remaining screen, reserving the complete
      // transport and timeline. Zoom and wrapped mobile controls are measured.
      const top = stage.getBoundingClientRect().top + window.scrollY
      const viewport = window.visualViewport?.height || window.innerHeight
      const height = Math.max(160, Math.floor(viewport - top - dock.getBoundingClientRect().height - 20))
      root.style.setProperty('--replay-stage-height', `${height}px`)
    })
  }
  const layoutObserver = new window.ResizeObserver(fitFirstScreen)
  layoutObserver.observe(root.querySelector('.lr-selectors'))
  layoutObserver.observe(root.querySelector('.lr-dock'))
  window.addEventListener('resize', fitFirstScreen)
  window.visualViewport?.addEventListener('resize', fitFirstScreen)
  function observeNavigation() {
    const header = document.querySelector('.cockpit-header'), tabs = document.querySelector('.cockpit-main > .workspace-tabs')
    if (header !== observedHeader) {
      if (observedHeader) layoutObserver.unobserve(observedHeader)
      if (header) layoutObserver.observe(header)
      observedHeader = header
    }
    if (tabs !== observedTabs) {
      if (observedTabs) layoutObserver.unobserve(observedTabs)
      if (tabs) layoutObserver.observe(tabs)
      observedTabs = tabs
    }
  }

  function navigate(next) {
    pendingSection = next
    document.querySelector('[data-workspace="data"]')?.click()
    const tab = document.getElementById(`section-${next}`)
    if (tab) { pendingSection = ''; tab.click() }
  }
  function updateUrl() {
    if (!visible || !selectedId || opening || refreshing) return
    const url = new URL(document.defaultView.location.href)
    url.searchParams.set('experiment', selectedId)
    url.searchParams.set('view', section)
    url.searchParams.set('robot', RECORDED_ROBOT)
    window.history.replaceState({ ...window.history.state, moonroboView: true }, '', url)
    remember()
  }
  function renderCards() {
    const rows = filterExperiments(experiments, el('search').value, el('filter').value, replayIds)
    el('count').textContent = `${rows.length} / ${experiments.length}`
    el('cards').innerHTML = rows.map(experiment => {
      const id = experiment.experiment_id, passing = experiment.candidates.filter(c => c.producer_qualified).length
      const recorded = replayIds.includes(id)
      return `<article class="lw-card${id === selectedId ? ' is-selected' : ''}"><button class="lw-open" type="button" data-lw-experiment="${escape(id)}" aria-label="查看 ${escape(id)} 的结果" ${id === selectedId ? 'aria-current="true"' : ''}><span class="robo-glyph glyph-${recorded ? 'history' : 'flask'}" aria-hidden="true"></span><span class="lw-name" title="${escape(id)}">${escape(titles[id] || id)}</span><span class="lw-recording">${recorded ? '3D' : ''}</span><span class="lw-outcome ${passing ? 'is-pass' : ''}">${experiment.candidates.length ? passing ? `${passing} 个记录达标` : '未达标' : '协议验证'}</span><span class="lw-arrow" aria-hidden="true">↗</span></button></article>`
    }).join('') || (experiments.length
      ? '<div class="lw-empty"><p>没有匹配的实验。试试其他关键词。</p><button type="button" id="lw-reset">Clear filters</button></div>'
      : emptyRegistry)
  }
  async function loadResults() {
    if (!resultRequest) resultRequest = (async () => {
      const response = await fetchImpl('./results/smoke.json', { method: 'GET' })
      if (!response.ok) throw new Error('完整动作结果暂不可用，请刷新重试。')
      resultsPackage = inspectResults(await response.json())
      return resultsPackage
    })().catch(error => { resultRequest = null; throw error })
    return resultRequest
  }
  async function renderFullResult() {
    const token = ++resultGeneration, id = selectedId
    el('full').textContent = '正在读取已封存的动作结果…'
    try {
      const data = await loadResults()
      if (token !== resultGeneration || id !== selectedId) return
      const entry = data.evaluations.find(value => value.experiment_id === id)
      if (!entry) { el('full').innerHTML = '<p class="lw-empty">尚未导出这个实验的逐动作结果。</p>'; return }
      const evaluation = inspectResults({ ...data, evaluation: entry.evaluation }).evaluation
      el('full').innerHTML = `<div class="lw-metrics"><article><strong>${evaluation.n_failed}<small> / ${evaluation.n_clips}</small></strong><span>终止失败</span></article><article><strong>${number(evaluation.norm_return, 6)}</strong><span>平均归一化回报</span></article><article><strong>${evaluation.per_clip.filter(row => row.completed_full_duration).length}</strong><span>完整完成</span></article></div><div class="lw-filters"><label>搜索动作<input id="lw-motion-search" type="search" placeholder="动作名称"></label><label>动作类别<select id="lw-motion-group"><option value="">全部类别</option>${[...new Set(evaluation.per_clip.map(row => motionGroup(row.clip_id)))].map(group => `<option value="${escape(group)}">${escape(group)}</option>`).join('')}</select></label><span id="lw-motion-count" role="status"></span></div><div id="lw-motions" class="lw-motions"></div><details class="lw-source"><summary>数据来源</summary><p>封存结果 · ${escape(data.checked_at)} · 本次只读 smoke</p><a href="./results/${encodeURIComponent(entry.file)}" download>下载完整评测 JSON ↓</a></details>`
      const render = () => {
        const query = el('motion-search').value.toLowerCase().trim(), group = el('motion-group').value
        const rows = evaluation.per_clip.filter(row => row.clip_id.toLowerCase().includes(query) && (!group || motionGroup(row.clip_id) === group))
        el('motion-count').textContent = `${rows.length} / ${evaluation.n_clips} 条动作`
        el('motions').innerHTML = rows.map(row => {
          const rmse = row.strict_tracking?.rmse || {}
          return `<details class="lw-motion"><summary><strong>${escape(row.clip_id)}</strong><span>${number(row.executed_steps * .02, 2)} / ${number(row.expected_steps * .02, 2)} s</span><span class="${row.failed ? 'le-failed' : 'le-reported-pass'}">${row.failed ? '终止失败' : '未触发终止'}</span><span aria-hidden="true">＋</span></summary><dl><dt>归一化回报</dt><dd>${number(row.normalized_return, 6)}</dd><dt>关节误差</dt><dd>${number(rmse.joint_rmse_rad, 4)} rad</dd><dt>身体位置误差</dt><dd>${number(rmse.body_position_rmse_m, 4)} m</dd><dt>根部位置误差</dt><dd>${number(rmse.root_position_rmse_m, 4)} m</dd><dt>根部角度误差</dt><dd>${number(rmse.root_orientation_rmse_rad, 4)} rad</dd></dl></details>`
        }).join('') || '<p class="lw-empty">没有匹配的动作。</p>'
      }
      el('motion-search').addEventListener('input', render)
      el('motion-group').addEventListener('change', render)
      render()
    } catch (error) { if (token === resultGeneration) el('full').textContent = error.message }
  }
  function activateSection() {
    const available = replayIds.includes(selectedId)
    const selectors = root.querySelector('.lr-selectors')
    const refreshParent = section === 'experiments' ? el('experiments').querySelector('.lw-filters') : context
    if (el('refresh').parentNode !== refreshParent) refreshParent.append(el('refresh'))
    if (section === 'replay' && available) {
      if (context.parentNode !== selectors) selectors.prepend(context)
    } else if (context.parentNode !== root) root.insertBefore(context, el('status'))
    el('replay-empty').hidden = available || refreshing
    el('show-recordings').hidden = !replayIds.length
    el('replay-help').hidden = Boolean(replayIds.length)
    el('player').hidden = !available
    replay.setActive(visible && section === 'replay' && available)
    if (visible && !refreshing && !opening) {
      if (section === 'replay' && available) pending = replay.selectExperiment(selectedId, view.clipId ? view : undefined)
      if (section === 'results' && restoreTrial) {
        restoreTrial = false
        pending = candidates.restoreTrial(view)
      }
    }
    fitFirstScreen()
  }
  function selectExperiment(id, saved) {
    const experiment = experiments.find(value => value.experiment_id === id)
    if (!experiment || id === selectedId || refreshing) return
    replay.selectExperiment('')
    opening = undefined
    view = { ...saved, experimentId: id }
    restoreTrial = view.seed != null
    el('status').dataset.error = 'false'
    el('status').textContent = `本地服务已连接 · ${experiments.length} 个实验 · ${replayIds.length} 个含 3D 回放`
    selectedId = id; ++resultGeneration
    window.dispatchEvent(new window.CustomEvent('moonrobo:experiment-selected', { detail: { experimentId: id } }))
    el('experiment').value = id
    candidates.selectExperiment(id)
    const full = experiment.candidates.length === 0
    el('candidates').hidden = full; el('full').hidden = !full
    if (full) pending = renderFullResult()
    if (restoreTrial && full) {
      el('status').dataset.error = 'true'
      el('status').textContent = 'This experiment no longer lists the saved candidate. Choose another experiment.'
      restoreTrial = false
    } else if (view.clipId && !replayIds.includes(id)) {
      el('status').dataset.error = 'true'
      el('status').textContent = 'This experiment no longer has the saved 3D recording. Choose another experiment.'
    }
    renderCards(); activateSection()
    if (saved || section !== 'experiments') updateUrl()
  }
  async function refresh() {
    if (refreshing) return
    replay.pause()
    refreshing = true; el('refresh').disabled = true
    el('experiment').disabled = true
    el('status').dataset.loading = 'true'; el('status').dataset.error = 'false'
    el('status').textContent = '正在连接本地实验…'
    const registry = await candidates.refresh()
    if (disposed) return
    refreshing = false; el('refresh').disabled = false
    el('status').dataset.loading = 'false'
    if (!registry) {
      if (opening) {
        experiments = []; replayIds = []
        el('count').textContent = ''
      }
      el('experiment').disabled = !experiments.length
      if (!experiments.length) {
        el('cards').replaceChildren()
        el('show-recordings').hidden = true
        el('experiment').replaceChildren()
        el('search').disabled = el('filter').disabled = true
      }
      el('status').dataset.error = 'true'
      el('status').textContent = '实验服务暂不可用。已打开的回放可继续查看，点击刷新重试。'
      return
    }
    experiments = [...registry.experiments].sort((a, b) => Number(registry.replayIds.includes(b.experiment_id)) - Number(registry.replayIds.includes(a.experiment_id)) || a.experiment_id.localeCompare(b.experiment_id))
    replayIds = registry.replayIds.filter(id => experiments.some(value => value.experiment_id === id))
    el('experiment').replaceChildren(...experiments.map(value => {
      const option = document.createElement('option'); option.value = value.experiment_id
      option.textContent = titles[value.experiment_id]?.replace('参考动作 · ', '').replace('SuperMimic · ', '') || value.experiment_id
      return option
    }))
    el('experiment').disabled = !experiments.length
    el('search').disabled = el('filter').disabled = !experiments.length
    el('results').querySelector(':scope > .lw-overview-link').hidden = !experiments.length
    const saved = opening || view
    const next = saved?.experimentId || experiments[0]?.experiment_id
    selectedId = ''
    if (next && experiments.filter(value => value.experiment_id === next).length === 1) {
      selectExperiment(next, saved)
    } else {
      ++resultGeneration; replay.selectExperiment('')
      if (experiments.length) el('experiment').selectedIndex = -1
      else el('experiment').innerHTML = '<option value="">No experiments for this robot</option>'
      el('status').textContent = ''
      el('candidates').hidden = true; el('full').hidden = false
      el('full').innerHTML = experiments.length ? '' : emptyRegistry
      if (saved) {
        opening = saved
        el('status').dataset.error = 'true'
        el('status').innerHTML = '<span>The requested experiment is unavailable in this RoboBook. Choose an experiment or refresh.</span> <code class="lw-id" translate="no"></code>'
        el('status').querySelector('code').textContent = saved.experimentId
        el('search').value = el('filter').value = ''
        if (visible && section !== 'experiments') navigate('experiments')
      }
      renderCards(); activateSection()
    }
  }
  function sync() {
    observeNavigation()
    const slot = app.querySelector('[data-learning-section]')
    if (pendingSection) {
      const tab = document.getElementById(`section-${pendingSection}`)
      if (tab) {
        pendingSection = ''
        if (tab.getAttribute('aria-selected') !== 'true') { tab.click(); return }
      }
    }
    const wasVisible = visible
    if (wasVisible && !slot) replay.setActive(false)
    visible = Boolean(slot)
    if (!slot) {
      if (root.parentNode !== parking) parking.append(root)
      return
    }
    const changed = !wasVisible || slot.dataset.learningSection !== section
    if (root.parentNode !== slot) slot.append(root)
    const next = slot.dataset.learningSection
    if (next !== section) {
      section = next
      root.dataset.section = section
      for (const name of ['experiments', 'results', 'replay']) el(name).hidden = name !== section
      updateUrl()
    }
    if (!loaded && !refreshing) { loaded = true; pending = refresh() }
    if (changed) { window.scrollTo(0, 0); activateSection() }
  }
  const observer = new document.defaultView.MutationObserver(sync)
  observer.observe(app, { childList: true, subtree: true, attributes: true, attributeFilter: ['data-learning-section'] })
  root.addEventListener('click', event => {
    const selection = event.target.closest('[data-lw-experiment]')
    if (selection) { selectExperiment(selection.dataset.lwExperiment); navigate('results') }
    const next = event.target.closest('[data-lw-go]')
    if (next) navigate(next.dataset.lwGo)
  })
  el('experiment').addEventListener('change', () => selectExperiment(el('experiment').value))
  el('refresh').addEventListener('click', () => { pending = refresh() })
  el('cards').addEventListener('click', event => {
    if (event.target.id !== 'lw-reset') return
    el('search').value = el('filter').value = ''
    renderCards()
    el('search').focus()
  })
  el('search').addEventListener('input', renderCards)
  el('filter').addEventListener('change', renderCards)
  el('show-recordings').addEventListener('click', () => { el('filter').value = 'replay'; el('search').value = ''; renderCards(); navigate('experiments') })
  function openExperiments(event) { if (event.target.closest?.('[data-open-learning-experiments]')) navigate('experiments') }
  function reopen(event) {
    const saved = event.detail
    if (saved?.kind !== 'g1' || !saved.experimentId || !['experiments', 'results', 'replay'].includes(saved.section)) return
    opening = saved
    if (!refreshing) loaded = false
    selectedId = ''
    ++resultGeneration
    replay.selectExperiment('')
    el('full').hidden = el('candidates').hidden = true
    navigate(saved.section)
    sync()
  }
  document.addEventListener('click', openExperiments)
  window.addEventListener('moonrobo:reopen-view', reopen)
  if (opening) navigate(opening.section)
  sync()
  return { async whenIdle() {
    await pending
    await Promise.all([candidates.whenIdle(), replay.whenIdle()])
  }, dispose() {
    disposed = true
    document.removeEventListener('click', openExperiments)
    window.removeEventListener('moonrobo:reopen-view', reopen)
    observer.disconnect(); layoutObserver.disconnect()
    window.removeEventListener('resize', fitFirstScreen)
    window.visualViewport?.removeEventListener('resize', fitFirstScreen)
    if (layoutFrame) window.cancelAnimationFrame(layoutFrame)
    replay.dispose(); root.remove()
  } }
}
