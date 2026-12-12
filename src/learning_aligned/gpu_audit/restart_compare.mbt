///|
let restart_cut = "step-2"

///|
let restart_fields : ReadOnlyArray[String] = [
  "state71", "root_pose", "root_com_velocity", "root_com_local", "joint_position",
  "joint_velocity", "shape_friction", "torso_com", "ground_friction",
]

///|
struct RestartPoint {
  widths : Array[Array[Int32]]
  values : Array[Double]
}

///|
#derive(ToJson)
struct RestartDifference {
  field : String
  row : Int32
  element : Int32
  expected_bits : Int64
  actual_bits : Int64
}

///|
#derive(ToJson)
struct RestartComparison {
  operation : String
  compared : Int32
  differing : Int32
  first : RestartDifference?
}

///|
fn restart_pack(
  value : @gpu.AuditReadback,
  count : Int32,
) -> RestartPoint raise {
  validate_readback(value, count)
  let groups = [
    value.state71,
    value.root_pose,
    value.root_com_velocity,
    value.root_com_local,
    value.joint_position,
    value.joint_velocity,
    value.shape_friction,
    value.torso_com,
    [value.ground_friction],
  ]
  let values = []
  for rows in groups {
    for row in rows {
      values.append(row)
    }
  }
  { widths: groups.map(rows => rows.map(row => row.length())), values, }
}

///|
fn restart_compare_point(
  operation : String,
  expected : ArrayView[Double],
  actual : RestartPoint,
  widths : Array[Array[Int32]],
) -> RestartComparison raise {
  guard widths.length() == restart_fields.length() &&
    widths == actual.widths &&
    expected.length() == actual.values.length() else {
    fail("APIC restart readback shape differs: " + operation)
  }
  let mut offset = 0
  let mut differing = 0
  let mut first = None
  for field, rows in widths {
    for row, count in rows {
      for element in 0..<count {
        let expected_value = expected[offset]
        let actual_value = actual.values[offset]
        guard finite(expected_value) && finite(actual_value) else {
          fail("nonfinite APIC restart readback: " + operation)
        }
        let expected_bits = expected_value.reinterpret_as_int64()
        let actual_bits = actual_value.reinterpret_as_int64()
        if expected_bits != actual_bits {
          differing += 1
          if first is None {
            first = Some({
              field: restart_fields[field],
              row,
              element,
              expected_bits,
              actual_bits,
            })
          }
        }
        offset += 1
      }
    }
  }
  guard offset == expected.length() else {
    fail("incomplete APIC readback layout")
  }
  { operation, compared: offset, differing, first, }
}

///|
fn restart_cut_index(tape : Tape) -> Int32 raise {
  for i, op in tape.operations {
    if op.id == restart_cut {
      guard op.kind == "step" &&
        tape.operations.get(i + 1) is Some(next) &&
        next.kind == "step" &&
        ["context", "reset", "refresh"].all(kind => {
          tape.operations[i + 1:].iter().any(op => op.kind == kind)
        }) else {
        fail("restart tape lacks the next step or a graph-role transition")
      }
      return i
    }
  }
  fail("restart tape has no checkpoint cut")
}
