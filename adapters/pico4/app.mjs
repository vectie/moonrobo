import { NeckPreview, testOrientation, ticksPerDegree } from './pose.mjs'
import { createXrView } from './xr-view.mjs'

const element = id => document.getElementById(id)
function updateText(id, value) {
  const node = element(id)
  if (node.textContent !== value) node.textContent = value
}

const preview = new NeckPreview()
const camera = element('camera')
const cameraContext = camera.getContext('2d', { alpha: false })
const xrCanvas = document.createElement('canvas')
xrCanvas.width = 640
xrCanvas.height = 500
const xrContext = xrCanvas.getContext('2d', { alpha: false })
const enter = element('enter')
const testButton = element('test-clutch')
let session = null
let testPressed = false
let received = -Infinity
let cameraState = 'Connecting'
let xrRevision = 0
let frameRevision = 0
let displayedRevision = -1
let hud = ''
let stopCamera

async function cameraRequest(path, signal, read) {
  const request = new AbortController()
  const cancel = () => request.abort()
  signal.addEventListener('abort', cancel, { once: true })
  const deadline = setTimeout(cancel, 1500)
  try {
    if (signal.aborted) cancel()
    const response = await fetch(path, { cache: 'no-store', signal: request.signal })
    if (!response.ok) throw new Error('Camera offline')
    return await read(response)
  } finally {
    clearTimeout(deadline)
    signal.removeEventListener('abort', cancel)
  }
}

function disconnectTestInput() {
  testPressed = false
  testButton.setAttribute('aria-pressed', 'false')
  testButton.textContent = 'Enable preview input'
  preview.reset()
}

function setCameraState(state) {
  cameraState = state
  const message = element('camera-message')
  message.hidden = state === 'Live'
  updateText('camera-message', state === 'Connecting' ? 'Connecting to the camera…' : 'Waiting for the D455 camera feed.')
  updateText('camera-status', state)
}

async function pollCamera(signal) {
  // Pull one fresh snapshot at a time. A slow connection cannot queue frames.
  try {
    const blob = await cameraRequest('/snapshot.jpg', signal, response => response.blob())
    const image = await createImageBitmap(blob)
    try {
      if (signal.aborted) return
      cameraContext.drawImage(image, 0, 0, camera.width, camera.height)
      received = performance.now()
      frameRevision += 1
      setCameraState('Live')
    } finally {
      image.close()
    }
  } catch {
    if (signal.aborted) return
    setCameraState('Camera offline')
    updateText('camera-detail', '')
  }
  if (!signal.aborted) setTimeout(() => pollCamera(signal), cameraState === 'Live' ? 55 : 750)
}

async function pollStatus(signal) {
  try {
    const status = await cameraRequest('/status', signal, response => response.json())
    if (!signal.aborted && cameraState === 'Live' && status.live) {
      updateText('camera-detail', `Source ${status.fps} fps · frame age ${status.frame_age_ms} ms`)
    }
  } catch {
    if (!signal.aborted) updateText('camera-detail', '')
  }
  if (!signal.aborted) setTimeout(() => pollStatus(signal), 1000)
}

function startCamera() {
  stopCamera?.abort()
  stopCamera = new AbortController()
  pollCamera(stopCamera.signal)
  pollStatus(stopCamera.signal)
}

function readout() {
  const [pan, tilt] = preview.position.map(ticks => (ticks / ticksPerDegree).toFixed(1))
  updateText('pan', `${pan}°`)
  updateText('tilt', `${tilt}°`)
  updateText('tracking-status', preview.active ? 'Following head pose' : 'Holding')
  return `Pan ${pan}°    Tilt ${tilt}°`
}

function updateXrTexture(live, text, tracking) {
  const nextHud = `Simulation   ·   ${text}   ·   ${tracking}`
  const revision = live ? frameRevision : -2
  if (nextHud === hud && revision === displayedRevision) return
  hud = nextHud
  displayedRevision = revision
  xrContext.fillStyle = '#101317'
  xrContext.fillRect(0, 0, 640, 500)
  if (live) {
    xrContext.drawImage(camera, 16, 6, 608, 456)
  } else {
    xrContext.font = '24px system-ui'
    xrContext.fillStyle = '#f1f5f8'
    xrContext.fillText('Waiting for D455 video', 24, 238)
  }
  xrContext.font = '17px system-ui'
  xrContext.fillStyle = '#a8dbc8'
  xrContext.fillText(hud, 16, 486, 608)
  xrRevision += 1
}

async function checkXr() {
  if (!window.isSecureContext) {
    updateText('xr-status', 'Open this page over trusted HTTPS on PICO 4.')
    return
  }
  try {
    if (await navigator.xr?.isSessionSupported('immersive-vr')) {
      enter.disabled = false
      updateText('xr-status', 'Ready for immersive VR.')
      return
    }
  } catch {
    updateText('xr-status', 'VR support could not be checked. Reopen the page in PICO Browser.')
    return
  }
  updateText('xr-status', 'Immersive VR is unavailable in this browser.')
}

testButton.addEventListener('click', () => {
  testPressed = !testPressed
  testButton.setAttribute('aria-pressed', String(testPressed))
  testButton.textContent = testPressed ? 'Release preview input' : 'Enable preview input'
})

function desktopFrame(now) {
  if (!session && !document.hidden) {
    preview.update(now, testOrientation(element('yaw').valueAsNumber, element('pitch').valueAsNumber), testPressed)
    readout()
  }
  requestAnimationFrame(desktopFrame)
}

enter.addEventListener('click', async () => {
  enter.disabled = true
  disconnectTestInput()
  let renderer
  let problem
  try {
    const active = await navigator.xr.requestSession('immersive-vr', { requiredFeatures: ['local'] })
    session = active
    testButton.disabled = true
    active.addEventListener('end', () => {
      renderer?.dispose()
      session = null
      testButton.disabled = false
      disconnectTestInput()
      enter.disabled = false
      updateText('xr-status', problem ?? 'VR session ended. Select Enter VR to start again.')
    }, { once: true })
    active.addEventListener('visibilitychange', () => preview.reset())
    active.addEventListener('inputsourceschange', () => preview.reset())
    const space = await active.requestReferenceSpace('local')
    space.addEventListener('reset', () => preview.reset())
    renderer = await createXrView(active)
    if (session !== active) {
      renderer.dispose()
      return
    }
    updateText('xr-status', 'Immersive VR active.')
    function frame(time, xrFrame) {
      const pose = xrFrame.getViewerPose(space)
      const right = [...active.inputSources].find(source =>
        source.handedness === 'right' && source.gamepad?.mapping === 'xr-standard')
      const trigger = right?.gamepad.buttons[0]
      const live = cameraState === 'Live' && performance.now() - received < 1500
      const tracking = active.visibilityState === 'visible' && pose && !pose.emulatedPosition
      preview.update(time, tracking && live ? pose.transform.orientation : null, trigger?.pressed)
      const message = !live ? 'Camera offline' : !tracking ? 'Tracking lost'
        : !trigger ? 'Right controller missing' : preview.active ? 'Following' : 'Release, then hold right trigger'
      updateXrTexture(live, readout(), message)
      try {
        renderer.draw(pose, xrCanvas, xrRevision)
        active.requestAnimationFrame(frame)
      } catch {
        problem = 'VR display disconnected. Select Enter VR to retry.'
        preview.reset()
        active.end().catch(() => {})
      }
    }
    active.requestAnimationFrame(frame)
  } catch (error) {
    problem = `Could not enter VR. ${error.message}`
    if (session) await session.end().catch(() => {})
    enter.disabled = false
    updateText('xr-status', problem)
  }
})

document.addEventListener('visibilitychange', () => {
  if (!session && document.hidden) disconnectTestInput()
})
window.addEventListener('pagehide', () => {
  disconnectTestInput()
  stopCamera?.abort()
  session?.end().catch(() => {})
})
window.addEventListener('pageshow', event => { if (event.persisted) startCamera() })

startCamera()
checkXr()
requestAnimationFrame(desktopFrame)
