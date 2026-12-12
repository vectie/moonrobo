///|
/// Decode only finite coordinates from the cockpit's packed little-endian
/// vertex/index format or binary STL. Triangle data is never executable.
pub fn triangles(
  b : Bytes,
  packed : Bool,
) -> (Array[@geo.Vec3], Array[Int32]) raise {
  let vertices = []
  let indices = []
  fn read_vertex(offset : Int32) -> @geo.Vec3 {
    fn f(i : Int32) -> Double {
      Float::reinterpret_from_uint(b.unsafe_read_uint32_le(offset + i)).to_double()
    }
    @geo.vec3(f(0), f(4), f(8))
  }
  if packed {
    guard b.length() >= 8 else { fail("short mesh") }
    let n = b.unsafe_read_uint32_le(0).reinterpret_as_int()
    let m = b.unsafe_read_uint32_le(4).reinterpret_as_int()
    guard n >= 3 &&
      n <= 1500000 &&
      m >= 3 &&
      m <= 4500000 &&
      m % 3 == 0 &&
      b.length() == 8 + 12 * n + 4 * m else {
      fail("invalid packed mesh layout")
    }
    for i in 0..<n {
      vertices.push(read_vertex(8 + i * 12))
    }
    for i in 0..<m {
      let index = b
        .unsafe_read_uint32_le(8 + 12 * n + 4 * i)
        .reinterpret_as_int()
      guard index >= 0 && index < n else { fail("invalid packed mesh index") }
      indices.push(index)
    }
  } else {
    guard b.length() >= 84 else { fail("short STL") }
    let n = b.unsafe_read_uint32_le(80).reinterpret_as_int()
    guard n >= 1 && n <= 500000 && b.length() == 84 + 50 * n else {
      fail("invalid binary STL layout")
    }
    let seen : Map[(UInt32, UInt32, UInt32), Int32] = Map([])
    for i in 0..<n {
      for j in 0..<3 {
        let k = 96 + 50 * i + 12 * j
        let key = (
          b.unsafe_read_uint32_le(k),
          b.unsafe_read_uint32_le(k + 4),
          b.unsafe_read_uint32_le(k + 8),
        )
        if seen.get(key) is Some(index) {
          indices.push(index)
        } else {
          seen[key] = vertices.length()
          indices.push(vertices.length())
          vertices.push(read_vertex(k))
        }
      }
    }
  }
  guard vertices.all(p => p.length_squared() < 1.0e12) else {
    fail("invalid mesh coordinate")
  }
  (vertices, indices)
}

///|
fn collider(mesh : Visual, b : Bytes, packed : Bool) -> @art.Hull raise {
  let (vertices, indices) = triangles(b, packed)
  let points = if packed {
    let used = Array::make(vertices.length(), false)
    for index in indices {
      used[index] = true
    }
    let result = []
    for i, p in vertices {
      if used[i] {
        result.push(p)
      }
    }
    result
  } else {
    vertices
  }
  @art.Hull::new(mesh.body, points.map(p => mesh.placement.transform_point(p)))
}

///|
/// Attach the exact local vertices used for convex support queries. The
/// caller provides bytes in collider order after resolving the asset catalog.
pub fn Scene::attach(
  self : Scene,
  buffers : Array[(Bytes, Bool)],
) -> Scene raise {
  guard buffers.length() == self.collision_meshes.length() else {
    fail("missing collision mesh")
  }
  let hulls = []
  let mut packed_meshes = 0
  let mut remaining = 96 * 1024 * 1024
  for i, data in buffers {
    remaining -= data.0.length()
    guard remaining >= 0 else { fail("collision asset budget exceeded") }
    hulls.push(collider(self.collision_meshes[i], data.0, data.1))
    if data.1 {
      packed_meshes += 1
    }
  }
  let t = self.tree
  let tree = @art.Tree::new(
    t.links,
    t.hinges,
    t.pads,
    hulls~,
    pairs=t.pairs,
    gravity=t.gravity,
    floor=t.floor,
    fixed_root=t.fixed_root,
  )
  { ..self, tree, packed_meshes, }
}
