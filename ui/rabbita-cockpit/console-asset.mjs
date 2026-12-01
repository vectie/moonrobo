import { execFileSync } from 'node:child_process'
import { mkdtempSync, readFileSync, rmSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { fileURLToPath } from 'node:url'

const repo = fileURLToPath(new URL('../../', import.meta.url))
const fileName = 'robot-console-sim.html'

export function robotConsoleAsset() {
  function build() {
    const directory = mkdtempSync(join(tmpdir(), 'moonrobo-console-'))
    const output = join(directory, fileName)
    try {
      execFileSync('moon', ['run', '--target', 'native', 'scripts/package_robot_console_sim.mbtx', '--', output], {
        cwd: repo,
        stdio: 'inherit',
      })
      return readFileSync(output, 'utf8')
    } finally {
      rmSync(directory, { recursive: true, force: true })
    }
  }
  return {
    name: 'moonrobo-console',
    configureServer(server) {
      const route = server.config.base + fileName
      server.middlewares.use((request, response, next) => {
        if (request.url?.split('?', 1)[0] !== route) return next()
        try {
          const source = build()
          response.setHeader('Content-Type', 'text/html; charset=utf-8')
          response.setHeader('Cache-Control', 'no-store')
          response.end(source)
        } catch (error) {
          next(error)
        }
      })
    },
    generateBundle() {
      this.emitFile({ type: 'asset', fileName, source: build() })
    },
  }
}
