///|
fn simple_asset() -> String {
  (
    #|<mujoco>
    #|<default><position kp="12" dampratio="0.5" inheritrange="1"/>
    #|<default class="limb"><joint range="-90 90" damping="0.25"/>
    #|<default class="toe"><geom type="capsule" size="0.02" mass="0.1" contype="0" conaffinity="0"/></default>
    #|</default></default>
    #|<worldbody><body name="torso"><freejoint/><geom size="0.1" mass="1"/>
    #|<body name="foot" childclass="toe"><joint name="j"/><geom name="sole" fromto="-0.1 0 -0.2 0.1 0 -0.2"/></body>
    #|</body></worldbody><actuator><position joint="j"/></actuator>
    #|<contact><pair geom1="ground" geom2="sole"/></contact></mujoco>
  )
}

///|
test "resolve a single sibling model with inherited defaults and named contact pairs" {
  let xml =
    #|<mujoco><include file="robot.xml"/><worldbody><geom name="ground" type="plane"/></worldbody></mujoco>
  let scene = @tree.load(xml, resolver=name => {
    assert_eq(name, "robot.xml")
    simple_asset()
  })
  assert_eq(scene.joints, ["j"])
  assert_eq(scene.tree.pairs.length(), 1)
  let h = scene.tree.hinges[0]
  assert_eq(h.damping, 0.25)
  assert_eq(h.kp, 12.0)
  assert_true(h.kd > 0)
  assert_true((h.upper - 1.5707963267948966).abs() < 1.0e-12)
  assert_eq(scene.limits[0], (h.lower, h.upper))
  assert_eq(scene.shapes[2].kind, "capsule")
  assert_eq(scene.shapes[2].size, [0.02, 0.1])
}

///|
test "the resolver cannot follow nested or non-local includes" {
  let mut reads = 0
  for
    path in ["../x.xml", "/x.xml", "sub/x.xml", "file:x.xml", "x.obj", "a.xml"] {
    let xml = "<mujoco><include file=\"" + path + "\"/></mujoco>"
    try
      @tree.load(xml, resolver=_ => {
        reads += 1
        xml
      })
    catch {
      _ => ()
    } noraise {
      _ => fail("unsafe include")
    }
  }
  assert_eq(reads, 1)
}

///|
test "inspect joint coordinates independently from vendor motor definitions" {
  let xml =
    #|<mujoco><worldbody><body name="base"><inertial pos="0 0 0" mass="1" diaginertia="1 1 1"/>
    #|<body name="arm"><joint name="elbow"/><inertial pos="0 0 0" mass="0.5" diaginertia="1 1 1"/>
    #|<geom type="mesh" mesh="vendor"/></body></body></worldbody>
    #|<actuator><motor joint="elbow" gear="50"/></actuator></mujoco>
  let scene = @tree.inspect_description(xml)
  assert_eq(scene.bodies, ["base", "arm"])
  assert_eq(scene.joints, ["elbow"])
  assert_eq(scene.tree.hinges[0].max_force, 0.0)
  assert_true(scene.shapes.is_empty())
}
