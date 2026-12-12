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
  // Inspect the generated vertices through MoonRend's bounds on all three axes.
  function checkBounds(shape, halfSize) {
    const geometry = primitiveGeometry(shape)
    geometry.computeBoundingBox()
    const { min, max } = geometry.boundingBox
    for (const axis of ['x', 'y', 'z']) {
      assert.ok(Math.abs(min[axis] + halfSize[axis]) < 1e-6, shape.geometry_kind + ' min ' + axis)
      assert.ok(Math.abs(max[axis] - halfSize[axis]) < 1e-6, shape.geometry_kind + ' max ' + axis)
    }
  }
  checkBounds({ geometry_kind: 'cylinder', radius: .035, length: .12 }, { x: .035, y: .035, z: .06 })
  checkBounds({ geometry_kind: 'box', size: '.22 .16 .18' }, { x: .11, y: .08, z: .09 })
  checkBounds({ geometry_kind: 'sphere', radius: .02 }, { x: .02, y: .02, z: .02 })
  assert.throws(() => primitiveGeometry({ geometry_kind: 'box', size: '.22 0 .18' }))
})

test('packaged assets use book-relative URLs even with spaces and non-ASCII host paths', () => {
  const root = '/Users/示例/Library/Application Support/app.vectie.moonrobo/robobook/'
  const viewport = { resolved_path: root + 'model/robot.urdf', source_path: 'model/robot.urdf' }
  assert.equal(meshAssetPath(viewport, { resolved_mesh_path: root + 'model/meshes/base.obj' }), '/api/robobook/assets/model/meshes/base.obj')
  assert.equal(meshAssetPath(viewport, { mesh_filename: 'meshes/other.STL' }), '/api/robobook/assets/model/meshes/other.STL')
  assert.equal(meshAssetPath(viewport, { mesh_filename: 'https://example.org/a.obj' }), '')
})
