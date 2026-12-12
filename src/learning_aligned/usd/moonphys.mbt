///|
fn identifier(value : String) -> String raise {
  guard !value.is_empty() && value.length() <= 128 else {
    fail("invalid USD identifier")
  }
  let mut first = true
  for c in value.iter() {
    guard (c >= 'a' && c <= 'z') ||
      (c >= 'A' && c <= 'Z') ||
      c == '_' ||
      (!first && c >= '0' && c <= '9') else {
      fail("unsupported USD identifier")
    }
    first = false
  }
  value
}

///|
fn xyz(p : @geo.Vec3) -> String {
  "(\{p.x}, \{p.y}, \{p.z})"
}

///|
fn rotation(r : @geo.Basis3) -> String {
  let q = @physics.quaternion_wxyz(r)
  "(\{q[0]}, \{q[1]}, \{q[2]}, \{q[3]})"
}

///|
fn transform(
  out : StringBuilder,
  t : @geo.Transform3,
  scale? : Array[Double],
) -> Unit {
  out.write_string("double3 xformOp:translate = \{xyz(t.translation)}\n")
  out.write_string("quatf xformOp:orient = \{rotation(t.basis)}\n")
  let extra = if scale is Some(s) {
    out.write_string("double3 xformOp:scale = (\{s[0]}, \{s[1]}, \{s[2]})\n")
    ", \"xformOp:scale\""
  } else {
    ""
  }
  out.write_string(
    "uniform token[] xformOpOrder = [\"xformOp:translate\", \"xformOp:orient\"\{extra}]\n",
  )
}

///|
fn geometry(
  out : StringBuilder,
  view : @physics.ModelView,
  id : Int32,
) -> Unit raise {
  let g = view.model.shapes[id]
  let name = if g.name == "" { "geom_\{id}" } else { identifier(g.name) }
  let kind = match g.kind {
    "sphere" => "Sphere"
    "plane" => "Plane"
    "box" => "Cube"
    "mesh" => "Mesh"
    "cylinder" => "Cylinder"
    _ => fail("unsupported scene shape")
  }
  let schemas = ["MaterialBindingAPI"]
  if g.active {
    schemas.push("PhysicsCollisionAPI")
    if kind == "Mesh" {
      schemas.push("PhysicsMeshCollisionAPI")
    }
  }
  out.write_string(
    "def \{kind} \"\{name}\" (prepend apiSchemas = \{Json(schemas).stringify()}) {\n",
  )
  let s = g.size
  transform(
    out,
    g.placement,
    scale?=if kind == "Cube" { Some(s) } else { None },
  )
  let c = g.color
  out.write_string(
    "color3f[] primvars:displayColor = [(\{c[0]}, \{c[1]}, \{c[2]})]\n",
  )
  out.write_string("float[] primvars:displayOpacity = [\{c[3]}]\n")
  match g.kind {
    "mesh" => {
      let (points, indices) = view.mesh(id)
      out.write_string("point3f[] points = [")
      for i, p in points {
        if i > 0 {
          out.write_string(",")
        }
        out.write_string(xyz(p))
      }
      out.write_string("]\nint[] faceVertexCounts = [")
      for i in 0..<(indices.length() / 3) {
        if i > 0 {
          out.write_string(",")
        }
        out.write_string("3")
      }
      out.write_string("]\nint[] faceVertexIndices = [")
      for i, index in indices {
        if i > 0 {
          out.write_string(",")
        }
        out.write_string(index.to_string())
      }
      out.write_string("]\nuniform token subdivisionScheme = \"none\"\n")
      if g.active {
        out.write_string(
          "uniform token physics:approximation = \"convexHull\"\n",
        )
      }
    }
    "box" => out.write_string("double size = 2\n")
    "sphere" => out.write_string("double radius = \{s[0]}\n")
    "cylinder" =>
      out.write_string(
        "double radius = \{s[0]}\ndouble height = \{2.0*s[1]}\nuniform token axis = \"Z\"\n",
      )
    "plane" => {
      let width = if s[0] > 0 { 2.0 * s[0] } else { 2.0 }
      let length = if s[1] > 0 { 2.0 * s[1] } else { 2.0 }
      out.write_string(
        "double width = \{width}\ndouble length = \{length}\nuniform token axis = \"Z\"\ncustom bool moonrobo:infiniteCollisionPlane = true\n",
      )
    }
    _ => fail("unsupported geometry")
  }
  if g.active {
    out.write_string(
      "bool physics:collisionEnabled = true\nrel material:binding:physics = <Material>\n",
    )
    out.write_string(
      "def Material \"Material\" (prepend apiSchemas = [\"PhysicsMaterialAPI\"]) {\n",
    )
    out.write_string(
      "float physics:staticFriction = \{g.friction}\nfloat physics:dynamicFriction = \{g.friction}\nfloat physics:restitution = 0\n}\n",
    )
  }
  out.write_string("}\n")
}

///|
fn align_x(axis : @geo.Vec3) -> @geo.Basis3 {
  let x = @geo.vec3(1, 0, 0)
  let v = x.cross(axis)
  if v.length_squared() < 1.0e-20 {
    if axis.x >= 0 {
      @geo.identity_basis3()
    } else {
      @geo.yaw_basis3(@math.PI)
    }
  } else {
    @geo.axis_angle_basis3(
      @geo.normalized_axis(v),
      @math.atan2(v.length(), axis.x),
    )
  }
}

///|
/// Export rest transforms in metres and angular bounds in degrees. Fold
/// massless fixed frames under their nearest massive ancestor, retaining the
/// original rigid-body owners and their fixed-joint collision exclusions.
fn stage(view : @physics.ModelView, self_collision : Bool) -> String raise {
  let model = view.model
  let links = model.tree.links
  let frames = model.tree.forward(model.initial).frames
  let names = model.bodies.map(identifier)
  let joints = model.joints.map(identifier)
  let owners : Array[Int32] = []
  let weld : Array[Int32] = []
  for i, l in links {
    guard l.mass > 0 || (l.parent >= 0 && l.hinge < 0) else {
      fail("massless moving body")
    }
    owners.push(if l.mass > 0 { i } else { owners[l.parent] })
    weld.push(if i == 0 || l.hinge >= 0 { i } else { weld[l.parent] })
  }
  fn relative(i : Int32, parent : Int32) -> @geo.Transform3 {
    let mut t = links[i].offset
    let mut p = links[i].parent
    while p != parent {
      t = links[p].offset.compose(t)
      p = links[p].parent
    }
    t
  }
  let out = StringBuilder()
  out.write_string(
    "#usda 1.0\n(\ndefaultPrim = \"G1\"\nmetersPerUnit = 1\nkilogramsPerUnit = 1\nupAxis = \"Z\"\n)\n",
  )
  out.write_string(
    "def Xform \"G1\" (prepend apiSchemas = [\"PhysicsArticulationRootAPI\"]) {\n",
  )
  out.write_string(
    "custom string moonrobo:conversion = \"moonphys-usdphysics-v1\"\n",
  )
  out.write_string(
    "custom string[] moonrobo:jointOrder = \{Json(joints).stringify()}\n",
  )
  out.write_string("def Scope \"Links\" {\n")
  for i, l in links {
    if owners[i] != i {
      continue
    }
    out.write_string(
      "def Xform \"\{names[i]}\" (prepend apiSchemas = [\"PhysicsRigidBodyAPI\", \"PhysicsMassAPI\", \"PhysicsFilteredPairsAPI\"]) {\n",
    )
    transform(out, frames[i].pose)
    out.write_string(
      "float physics:mass = \{l.mass}\nbool physics:rigidBodyEnabled = true\n",
    )
    out.write_string(
      "point3f physics:centerOfMass = \{xyz(l.center)}\nfloat3 physics:diagonalInertia = \{xyz(l.inertia)}\n",
    )
    out.write_string("quatf physics:principalAxes = \{rotation(l.principal)}\n")
    let pairs = []
    for j, owner in owners {
      if j != i && j == owner && (!self_collision || weld[i] == weld[j]) {
        pairs.push("</G1/Links/\{names[j]}>")
      }
    }
    out.write_string("rel physics:filteredPairs = [" + pairs.join(", ") + "]\n")
    for j, owner in owners {
      if owner != i {
        continue
      }
      if i != j {
        out.write_string("def Xform \"\{names[j]}\" {\n")
        transform(out, relative(j, i))
      }
      for k, g in model.shapes {
        if g.body == j {
          geometry(out, view, k)
        }
      }
      if i != j {
        out.write_string("}\n")
      }
    }
    out.write_string("}\n")
  }
  out.write_string("}\ndef Scope \"Joints\" {\n")
  for i, l in links {
    if i == 0 || owners[i] != i {
      continue
    }
    let parent = owners[l.parent]
    let t = relative(i, parent)
    let (p, r) = if l.hinge < 0 {
      out.write_string("def PhysicsFixedJoint \"fixed_\{names[i]}\" {\n")
      (@geo.vec3(0, 0, 0), @geo.identity_basis3())
    } else {
      let h = model.tree.hinges[l.hinge]
      guard h.reference == 0 else {
        fail("nonzero hinge reference needs a USD coordinate remap")
      }
      out.write_string("def PhysicsRevoluteJoint \"\{joints[l.hinge]}\" {\n")
      out.write_string(
        "uniform token physics:axis = \"X\"\ncustom int moonrobo:hingeIndex = \{l.hinge}\n",
      )
      out.write_string("custom double moonrobo:armature = \{h.armature}\n")
      let degrees = 180.0 / @math.PI
      if h.lower > -1.0e99 {
        out.write_string("float physics:lowerLimit = \{h.lower*degrees}\n")
      }
      if h.upper < 1.0e99 {
        out.write_string("float physics:upperLimit = \{h.upper*degrees}\n")
      }
      (h.anchor, align_x(h.axis))
    }
    out.write_string(
      "rel physics:body0 = </G1/Links/\{names[parent]}>\nrel physics:body1 = </G1/Links/\{names[i]}>\n",
    )
    out.write_string("bool physics:collisionEnabled = false\n")
    out.write_string(
      "point3f physics:localPos0 = \{xyz(t.transform_point(p))}\npoint3f physics:localPos1 = \{xyz(p)}\n",
    )
    out.write_string(
      "quatf physics:localRot0 = \{rotation(t.basis.mul_basis3(r))}\nquatf physics:localRot1 = \{rotation(r)}\n}\n",
    )
  }
  out.write_string("}\n}\n")
  for k, g in model.shapes {
    if g.body < 0 {
      geometry(out, view, k)
    }
  }
  out.to_string()
}

///|
async fn write_moonphys(
  source : String,
  source_hash : String,
  output : String,
  self_collisions : Bool,
) -> Json {
  let runtime = @physics.Runtime::open("moonphys", source)
  let view = runtime.model_view(source)
  guard runtime.model_identity() is Some({ "scene_sha256": String(hash), .. }) &&
    hash == source_hash else {
    fail("scene changed during conversion")
  }
  guard view.model.bodies[0] == "pelvis" && view.model.joints.length() == 29 else {
    fail("G1 model required")
  }
  let bytes = @utf8.encode(stage(view, self_collisions))
  @fs.write_file(output, bytes, create_mode=CreateNew)
  let receipt : Json = {
    "format": "moonrobo.aligned-moonphys-usd-conversion.v1",
    "source_mjcf": source,
    "source_sha256": source_hash,
    "model_identity": runtime.model_identity().unwrap_or(Json::null()),
    "output_usda": output,
    "output_sha256": @artifacts.sha256(bytes),
    "self_collisions": self_collisions,
    "representation": "UsdGeom and UsdPhysics with body-local meshes, explicit colors, inertias and joints",
    "python_used": false,
    "simulation_executed": false,
    "isaac_importer_bitwise_equivalence": false,
    "openusd_validation_executed": false,
    "gpu_validation_executed": false,
  }
  ignore(@artifacts.save_json(output + ".receipt.json", receipt))
  receipt
}
