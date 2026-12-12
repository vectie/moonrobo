import * as THREE from 'three'
import { STLLoader } from 'three/examples/jsm/loaders/STLLoader.js'

const loader = new STLLoader()
const geometryCache = new Map()
const pendingLoads = new Map()

function finiteAttributeArray(attribute, itemSize) {
  if (!attribute?.array) return null
  const source = attribute.array
  const clean = []
  const stride = itemSize * 3
  let removed = 0

  for (let index = 0; index + stride - 1 < source.length; index += stride) {
    let valid = true
    for (let offset = 0; offset < stride; offset += 1) {
      const value = source[index + offset]
      if (!Number.isFinite(value)) {
        valid = false
        break
      }
    }
    if (valid) {
      for (let offset = 0; offset < stride; offset += 1) clean.push(source[index + offset])
    } else {
      removed += 1
    }
  }

  return { array: new Float32Array(clean), removed }
}

function sanitizeGeometry(geometry) {
  const position = finiteAttributeArray(geometry.getAttribute('position'), 3)
  if (!position || position.array.length === 0) {
    geometry.dispose()
    throw new Error('Mesh contains no finite triangles')
  }

  const normal = finiteAttributeArray(geometry.getAttribute('normal'), 3)
  const sanitized = new THREE.BufferGeometry()
  sanitized.setAttribute('position', new THREE.Float32BufferAttribute(position.array, 3))
  if (normal && normal.array.length === position.array.length) {
    sanitized.setAttribute('normal', new THREE.Float32BufferAttribute(normal.array, 3))
  } else {
    sanitized.computeVertexNormals()
  }
  sanitized.computeBoundingBox()
  sanitized.computeBoundingSphere()
  geometry.dispose()
  return {
    geometry: sanitized,
    removedTriangles: position.removed,
  }
}

async function fetchMesh(url) {
  const prefix = import.meta.env.BASE_URL.replace(/\/$/, '')
  const routedUrl = prefix && url.startsWith('/api/') ? `${prefix}${url}` : url
  const response = await fetch(routedUrl, { cache: 'no-store' })
  if (!response.ok) {
    throw new Error(`Mesh fetch failed ${response.status}`)
  }
  return await response.arrayBuffer()
}

async function loadMeshGeometryData(url) {
  if (geometryCache.has(url)) return geometryCache.get(url)
  if (pendingLoads.has(url)) return await pendingLoads.get(url)

  const pending = fetchMesh(url)
    .then(bytes => parseMesh(url, bytes))
    .then((data) => {
      geometryCache.set(url, data)
      return data
    })
    .finally(() => {
      pendingLoads.delete(url)
    })
  pendingLoads.set(url, pending)
  return await pending
}

export async function loadMeshGeometry(url) {
  const data = await loadMeshGeometryData(url)
  const geometry = data.geometry.clone()
  geometry.computeBoundingBox()
  geometry.computeBoundingSphere()
  return {
    geometry,
    removedTriangles: data.removedTriangles,
  }
}

// OBJLoader parses geometry locally. Ignore material libraries and never
// follow paths embedded in a model.
export async function parseMesh(url, bytes) {
  if (!/\.obj$/i.test(url)) return sanitizeGeometry(loader.parse(bytes))
  const { OBJLoader } = await import('three/examples/jsm/loaders/OBJLoader.js')
  const objects = new OBJLoader().parse(new TextDecoder().decode(bytes))
  const parts = []
  objects.traverse(object => {
    if (object.isMesh) parts.push(object.geometry.getAttribute('position').array)
    object.geometry?.dispose()
    for (const material of [object.material].flat()) material?.dispose()
  })
  const positions = new Float32Array(parts.reduce((count, part) => count + part.length, 0))
  let offset = 0
  for (const part of parts) { positions.set(part, offset); offset += part.length }
  const geometry = new THREE.BufferGeometry()
  geometry.setAttribute('position', new THREE.BufferAttribute(positions, 3))
  return sanitizeGeometry(geometry)
}

export function primitiveGeometry(item) {
  const positive = value => Number.isFinite(value) && value > 0
  if (item.geometry_kind === 'box') {
    const size = item.size.trim().split(/\s+/).map(Number)
    if (size.length === 3 && size.every(positive)) return new THREE.BoxGeometry(...size)
  }
  if (item.geometry_kind === 'sphere' && positive(item.radius)) {
    return new THREE.SphereGeometry(item.radius, 20, 12)
  }
  if (item.geometry_kind === 'cylinder' && positive(item.radius) && positive(item.length)) {
    return new THREE.CylinderGeometry(item.radius, item.radius, item.length, 24).rotateX(Math.PI / 2)
  }
  throw new Error('Missing or unsupported URDF dimensions')
}
