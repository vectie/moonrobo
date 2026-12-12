import {
  load,
  attach,
  description,
  advance,
} from "../_build/js/release/build/vectie/moonrobo/cmd/g1_physics/g1_physics.js";

export function dynamics(xml) {
  let scene = load(xml);
  if (!scene) throw Error("Unsupported MoonPhys scene");
  const model = JSON.parse(description(scene));
  if (model.engine !== "moonphys.articulation.v1" ||
      model.root !== "pelvis" || model.joints.length !== 29 ||
      model.dt !== 0.005 || model.supports < 8)
    throw Error("G1 MoonPhys dynamics contract mismatch");
  model.attach = (files, packed = false) => {
    const buffers = model.colliders.map((key) => {
      const buffer = files.get(key);
      if (!(buffer instanceof Uint8Array)) throw Error("Missing G1 collider " + key);
      return buffer;
    });
    const complete = attach(scene, buffers, packed);
    if (!complete) throw Error("Invalid G1 collision mesh");
    scene = complete;
  };
  model.createState = () => ({
    qpos: new Float64Array(36),
    qvel: new Float64Array(35),
    ctrl: new Float64Array(29),
    geom_xpos: new Float64Array(3 * model.meshes.length),
    geom_xmat: new Float64Array(9 * model.meshes.length),
  });
  model.evaluate = (data, steps = 0, mu = 1, force = null) => {
    if (!advance(scene, data.qpos, data.qvel, data.ctrl, steps,
                 mu, force?.x ?? 0, force?.y ?? 0,
                 data.geom_xpos, data.geom_xmat))
      throw Error("Invalid MoonPhys dynamics input or state");
  };
  return model;
}

// The renderer and collision loader both use body-local coordinates. Link
// mass and inertia always come from the scene.
function decodeSTL(bytes) {
  const view = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
  const faces = bytes.length >= 84 ? view.getUint32(80, true) : 0;
  if (!faces || faces > 500000 || bytes.length !== 84 + faces * 50)
    throw Error("Invalid G1 binary STL layout");
  const vertices = [], keys = new Map(), indices = new Uint32Array(faces * 3);
  for (let i = 0; i < faces; i++) {
    for (let j = 0; j < 3; j++) {
      const p = 96 + 50 * i + 12 * j;
      const x = view.getFloat32(p, true), y = view.getFloat32(p + 4, true),
        z = view.getFloat32(p + 8, true);
      if (![x, y, z].every(Number.isFinite)) throw Error("Invalid G1 vertex");
      const k = x + "," + y + "," + z;
      if (!keys.has(k)) {
        keys.set(k, vertices.length / 3);
        vertices.push(x, y, z);
      }
      indices[3 * i + j] = keys.get(k);
    }
  }
  return { vertices: new Float32Array(vertices), indices };
}

export function visuals(model, files) {
  const meshes = [], ids = new Map();
  for (const file of new Set(model.meshes)) {
    const bytes = files.get(file);
    if (!bytes) throw Error("Missing G1 mesh " + file);
    ids.set(file, meshes.length);
    meshes.push(decodeSTL(bytes));
  }
  if (!meshes.length) throw Error("Expected group 1 G1 mesh visuals");
  const vertexCount = meshes.reduce((n, m) => n + m.vertices.length, 0);
  const indexCount = meshes.reduce((n, m) => n + m.indices.length, 0);
  const vertices = new Float32Array(vertexCount), indices = new Uint32Array(indexCount);
  const vertexStart = [], faceStart = [];
  let v = 0, f = 0;
  for (const mesh of meshes) {
    vertexStart.push(v / 3);
    faceStart.push(f / 3);
    vertices.set(mesh.vertices, v);
    indices.set(mesh.indices, f);
    v += mesh.vertices.length;
    f += mesh.indices.length;
  }
  return {
    ngeom: model.meshes.length,
    geom_dataid: model.meshes.map((file) => ids.get(file)),
    geom_type: model.meshes.map(() => 7),
    geom_group: model.meshes.map(() => 1),
    geom_rgba: model.colors.flat(),
    mesh_vertadr: vertexStart, mesh_faceadr: faceStart,
    mesh_vertnum: meshes.map((m) => m.vertices.length / 3),
    mesh_facenum: meshes.map((m) => m.indices.length / 3),
    mesh_vert: vertices, mesh_face: indices,
  };
}
