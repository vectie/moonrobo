import { createServer as createHttpServer } from 'node:http'
import { createServer as createHttpsServer } from 'node:https'
import { timingSafeEqual } from 'node:crypto'
import { readFileSync } from 'node:fs'
import { pathToFileURL } from 'node:url'

const assetTypes = new Map([
  ['/', ['index.html', 'text/html; charset=utf-8']],
  ['/style.css', ['style.css', 'text/css; charset=utf-8']],
  ...['app', 'pose', 'xr-view'].map(name => [
    `/${name}.mjs`, [`${name}.mjs`, 'text/javascript; charset=utf-8']
  ])
])

const headers = {
  'Cache-Control': 'no-store',
  'Content-Security-Policy': "default-src 'self'; object-src 'none'; frame-ancestors 'none'; base-uri 'none'",
  'Permissions-Policy': 'xr-spatial-tracking=(self)',
  'X-Content-Type-Options': 'nosniff',
  'Referrer-Policy': 'no-referrer'
}

export function createAdapter({
  camera = 'http://127.0.0.1:4195', tls, password, fetchCamera = fetch
} = {}) {
  const source = new URL(camera)
  if (source.origin !== camera || source.protocol !== 'http:' ||
      source.hostname !== '127.0.0.1') {
    throw new Error('Camera origin must be a loopback HTTP URL such as http://127.0.0.1:4195')
  }
  if (tls && (!password || password.length < 16)) {
    throw new Error('HTTPS requires MOONROBO_VR_PASSWORD with at least 16 characters')
  }
  const expected = password && Buffer.from(`Basic ${Buffer.from(`moonrobo:${password}`).toString('base64')}`)
  const assets = new Map([...assetTypes].map(([path, [file, type]]) => [
    path, [readFileSync(new URL(file, import.meta.url)), type]
  ]))

  const handler = async (request, response) => {
    const send = (status, type, data, extra = {}) => {
      if (response.destroyed) return
      response.writeHead(status, { ...headers, 'Content-Type': type, ...extra })
      response.end(data)
    }
    if (expected) {
      const sent = Buffer.from(request.headers.authorization ?? '')
      if (sent.length !== expected.length || !timingSafeEqual(sent, expected)) {
        send(401, 'text/plain', 'Sign in to MoonRobo VR', {
          'WWW-Authenticate': 'Basic realm="MoonRobo VR", charset="UTF-8"'
        })
        return
      }
    }
    if (request.method !== 'GET') {
      send(405, 'text/plain', 'Method not allowed', { Allow: 'GET' })
      return
    }
    const path = request.url.split('?', 1)[0]
    if (assets.has(path)) {
      const [data, type] = assets.get(path)
      send(200, type, data)
      return
    }
    if (path !== '/status' && path !== '/snapshot.jpg') {
      send(404, 'text/plain', 'Not found')
      return
    }
    try {
      const upstream = await fetchCamera(new URL(path, source), {
        signal: AbortSignal.timeout(1200), redirect: 'error'
      })
      if (!upstream.ok) throw new Error('Camera unavailable')
      const data = Buffer.from(await upstream.arrayBuffer())
      send(200, path === '/status' ? 'application/json' : 'image/jpeg', data)
    } catch {
      send(503, 'text/plain', 'Camera unavailable')
    }
  }
  return tls ? createHttpsServer(tls, handler) : createHttpServer(handler)
}

if (process.argv[1] && pathToFileURL(process.argv[1]).href === import.meta.url) {
  const {
    MOONROBO_VR_HOST: host = '127.0.0.1', MOONROBO_VR_PORT: port = '4196',
    MOONROBO_VR_CERT: certFile, MOONROBO_VR_KEY: keyFile,
    MOONROBO_VR_PASSWORD: password, MOONROBO_VR_CAMERA: camera
  } = process.env
  if (Boolean(certFile) !== Boolean(keyFile) ||
      (host !== '127.0.0.1' && !certFile) || (password && !certFile)) {
    throw new Error('LAN access and password authentication require a TLS certificate and key')
  }
  const tls = certFile && { cert: readFileSync(certFile), key: readFileSync(keyFile) }
  const server = createAdapter({ camera, tls, password })
  server.listen(Number(port), host, () => {
    console.log(`MoonRobo PICO 4 · ${tls ? 'https' : 'http'}://${host}:${server.address().port}/`)
  })
}
