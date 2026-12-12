import test from 'node:test'
import { readFile } from 'node:fs/promises'
import assert from 'node:assert/strict'
import { meshAssetPath, parseMesh, primitiveGeometry } from './viewer/urdf-geometry.js'

test('the packaged E1 base OBJ loads as twelve triangles without external materials', async () => {
  const bytes = await readFile(new URL('../../examples/noetix-e1/model/meshes/base.obj', import.meta.url))
  const result = await parseMesh('base.obj', bytes)
  assert.equal(result.geometry.getAttribute('position').count, 36)
  assert.equal(result.removedTriangles, 0)
  assert.ok(Math.abs(result.geometry.boundingBox.max.z - .04) < 1e-6)
})

test('visual and collision primitives use the recorded size and URDF cylinder axis', () => {
  const cylinder = primitiveGeometry({ geometry_kind: 'cylinder', radius: .035, length: .12 })
  cylinder.computeBoundingBox()
  assert.ok(Math.abs(cylinder.boundingBox.max.x - .035) < 1e-6)
  assert.ok(Math.abs(cylinder.boundingBox.max.z - .06) < 1e-6)
  assert.equal(primitiveGeometry({ geometry_kind: 'box', size: '.22 .16 .18' }).parameters.height, .16)
  assert.equal(primitiveGeometry({ geometry_kind: 'sphere', radius: .02 }).parameters.radius, .02)
  assert.throws(() => primitiveGeometry({ geometry_kind: 'box', size: '.22 0 .18' }))
})

test('packaged assets use book-relative URLs even with spaces and non-ASCII host paths', () => {
  const root = '/Users/示例/Library/Application Support/app.vectie.moonrobo/robobook/'
  const viewport = { resolved_path: root + 'model/robot.urdf', source_path: 'model/robot.urdf' }
  assert.equal(meshAssetPath(viewport, { resolved_mesh_path: root + 'model/meshes/base.obj' }), '/api/robobook/assets/model/meshes/base.obj')
  assert.equal(meshAssetPath(viewport, { mesh_filename: 'meshes/other.STL' }), '/api/robobook/assets/model/meshes/other.STL')
  assert.equal(meshAssetPath(viewport, { mesh_filename: 'https://example.org/a.obj' }), '')
})
