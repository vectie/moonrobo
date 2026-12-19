///|
test "left shoulder override preserves the right SDK limit in a reordered capture" {
  let rows : Array[Json] = Array::makei(24, i => {
    let id = 23 - i
    let pos = match id {
      1 => -0.12217304763960307 // -7 degrees
      3 => 0.00019073123
      12 => 0.038
      23 => 12.5
      _ => 0.0
    }
    { "motor_id": Json(id), "pos": Json(pos) }
  })
  let frame : Json = { "last_motors": Json(rows) }
  let report = @sdk_e1.boundary_pose_report(profile(), frame, limits={
    "limits_deg": { "arm_l2_joint": [-5, 100] },
  })
  guard report
    is {
      "published": False,
      "changed": [left, right],
      "measured_rad_sdk_order": measured,
      "bounded_rad_sdk_order": bounded,
      ..
    } else {
    fail("expected two shoulder changes")
  }
  assert_true(
    left
    is {
      "name": "arm_l2_joint",
      "motor_id": 1,
      "source": "custom",
      "to_deg": -5,
      ..
    },
  )
  assert_true(
    right
    is {
      "name": "arm_r2_joint",
      "motor_id": 12,
      "source": "sdk",
      "to_deg": 0,
      ..
    },
  )
  let before : Array[Double] = @json.from_json(measured)
  let after : Array[Double] = @json.from_json(bounded)
  assert_eq(before.length(), 23)
  assert_eq(after.length(), 23)
  assert_eq(before[1], -0.12217304763960307)
  assert_eq(after[1], -0.08726646259971647)
  assert_eq(after[3], 0.00019073123)
  assert_eq(after[12], 0.0)
  for id, angle in before {
    if id != 1 && id != 12 {
      assert_eq(angle, after[id])
    }
  }
}

///|
test "an in-range SDK snapshot has no changes and needs no reserved reading" {
  let frame = snapshot()
  let joints = frame.joints[:23].map(m => { ..m, position: 0.0, })
  let input = Json(@sdk_e1.SdkE1Snapshot::{ ..frame, joints, })
  let report = @sdk_e1.boundary_pose_report(profile(), input)
  guard report
    is {
      "changed": [],
      "measured_rad_sdk_order": measured,
      "bounded_rad_sdk_order": bounded,
      ..
    } else {
    fail("expected an unchanged SDK snapshot")
  }
  assert_eq(measured, bounded)
}

///|
test "missing and duplicate motor IDs never become zero readings" {
  let frame = snapshot()
  let missing = Json(@sdk_e1.SdkE1Snapshot::{
    ..frame,
    joints: frame.joints[:22].to_owned(),
  })
  assert_true(
    (Some(@sdk_e1.boundary_pose_report(profile(), missing)) catch { _ => None })
    is None,
  )
  frame.joints[12] = frame.joints[1]
  assert_true(
    (Some(@sdk_e1.boundary_pose_report(profile(), Json(frame))) catch {
      _ => None
    })
    is None,
  )
}

///|
test "a misspelled or reserved joint cannot silently fall back to SDK limits" {
  for name in ["arm_l22_joint", "waist_2_joint"] {
    let ranges : Map[String, (Double, Double)] = Map([(name, (-5.0, 100.0))])
    let limits : Json = { "limits_deg": Json(ranges) }
    assert_true(
      (Some(@sdk_e1.boundary_pose_report(profile(), Json(snapshot()), limits~)) catch {
        _ => None
      })
      is None,
    )
  }
}
