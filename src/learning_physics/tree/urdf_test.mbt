///|
test "URDF principal frame preserves products of inertia and RPY" {
  let source =
    #|<robot name="a"><link name="base"><inertial>
    #|<mass value="2"/><origin xyz="0 0 0" rpy="0 0 1.5707963267948966"/>
    #|<inertia ixx="2" iyy="3" izz="4" ixy="0.2" ixz="0.3" iyz="0.1"/>
    #|</inertial></link><link name="arm"><inertial>
    #|<mass value="1"/><inertia ixx="1" iyy="1" izz="1" ixy="0" ixz="0" iyz="0"/>
    #|</inertial></link><joint type="revolute" name="j"><parent link="base"/>
    #|<child link="arm"/><limit lower="-1" upper="1" effort="20"/></joint></robot>
  let xml = @tree.urdf(source)
    .replace_all(
      old="<body name=\"base\">",
      new="<body name=\"base\"><freejoint/>",
    )
    .replace_all(
      old="</mujoco>",
      new="<actuator><position joint=\"j\"/></actuator></mujoco>",
    )
  let scene = @tree.load(xml)
  let body = scene.tree.links[0]
  let r = body.principal
  let d = body.inertia
  let a = [[r.xx, r.xy, r.xz], [r.yx, r.yy, r.yz], [r.zx, r.zy, r.zz]]
  let expected = [[3.0, -0.2, -0.1], [-0.2, 2.0, 0.3], [-0.1, 0.3, 4.0]]
  for i, row in a {
    for j, col in a {
      let actual = row[0] * d.x * col[0] +
        row[1] * d.y * col[1] +
        row[2] * d.z * col[2]
      assert_true((actual - expected[i][j]).abs() < 1.0e-12)
    }
  }
}

///|
test "reject cycles, relative escapes and invalid mesh tables" {
  let invalid = [
    "<robot><link name=\"x\"/><joint name=\"j\" type=\"fixed\"><parent link=\"x\"/><child link=\"x\"/></joint></robot>",
    "<robot><link name=\"x\"><collision><geometry><mesh filename=\"../x.STL\"/></geometry></collision></link></robot>",
  ]
  for xml in invalid {
    try @tree.urdf(xml) catch {
      _ => ()
    } noraise {
      _ => fail("invalid URDF accepted")
    }
  }
  try @tree.triangles(b"\xff\xff\xff\xff\xff\xff\xff\xff", true) catch {
    _ => ()
  } noraise {
    _ => fail("invalid table")
  }
}
