// Keep the focus anchor in the page, scoped to the in-memory inspection
// path. No navigation replay, synthetic activation, or persistent form state.
export function installInspectionFocus(app, win = window) {
  const stack = []
  let source
  app.addEventListener('click', event => {
    const trigger = event.target.closest('button,summary')
    if (!trigger) return
    source = {
      key: trigger.dataset.attemptKey,
      id: trigger.id,
      primary: trigger.classList.contains('operator-next-action'),
      all: trigger.classList.contains('attempt-all'),
      link: trigger.dataset.workLink,
      secondary: trigger.classList.contains('work-secondary'),
      scroll: win.scrollY,
    }
  }, true)
  win.__moonroboInspection = (depth, returning) => {
    const page = app.querySelector('#workspace-content')
    if (!page) return
    if (!returning) {
      stack.length = depth - 1
      stack.push(source)
      win.scrollTo(0, 0)
      const heading = page.querySelector('.attempt-detail') || page
      heading.focus({ preventScroll: true })
      return
    }
    const previous = stack[depth]
    stack.length = depth
    let target
    if (previous?.key) {
      target = [...page.querySelectorAll('[data-attempt-key]')].find(el => el.dataset.attemptKey === previous.key)
    } else if (previous?.id) {
      target = page.ownerDocument.getElementById(previous.id)
    } else if (previous?.link) {
      target = [...page.querySelectorAll('[data-work-link]')].find(el => el.dataset.workLink === previous.link)
    } else if (previous?.secondary) {
      target = page.querySelector('.work-secondary')
    } else if (previous?.primary || previous?.all) {
      target = page.querySelector(previous.primary ? '.operator-next-action:not(.is-danger)' : '.attempt-all')
    }
    for (let p = target?.parentElement; p && p !== page; p = p.parentElement) {
      if (p.matches('details')) p.open = true
    }
    win.scrollTo(0, previous?.scroll || 0)
    ;(target || page).focus({ preventScroll: true })
  }
}
