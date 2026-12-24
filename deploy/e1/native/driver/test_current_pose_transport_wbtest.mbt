///|
fn test_current_pose_transport_current() -> V raise {
  let mut v_sample = obj_none()
  v_sample = test_drum_transport_row()
  set(v_sample, txt("stage"), txt("hold"))
  set(
    get(get(v_sample, txt("motors")), int(19L)),
    txt("pos"),
    op("neg", [real(0.00476837158203125)]),
  )
  set(
    v_sample,
    txt("current_pose_commissioning"),
    dict([
      (txt("format"), txt("moonrobo.e1-current-pose-commissioning.v1")),
      (txt("scope"), txt("unchanged-raw-hold-and-elbows-only")),
      (
        txt("expected_knee_raw_rad"),
        get(get(get(v_sample, txt("motors")), int(19L)), txt("pos")),
      ),
      (txt("evidence_sha256"), op("mul", [txt("a"), int(64L)])),
    ]),
  )
  return v_sample
}

///|
test "the retired Atlas hold is not a sender stage, even with a measured pose" {
  boot()
  let row = test_current_pose_transport_current()
  let testcase = call(dependency("unittest"), "TestCase", [])
  under(
    call(testcase, "assertRaisesRegex", [
      built("AssertionError"),
      txt("unsupported transport stage"),
    ]),
    _ => {
      ignore(
        january_transport_validate_frame(
          row,
          obj_none(),
          obj_none(),
          txt("hold"),
          obj_none(),
          obj_none(),
          obj_none(),
        ),
      )
    },
  )
}

///|
test "measured knee and leg bounds still apply to supported and actor elbows" {
  boot()
  let testcase = call(dependency("unittest"), "TestCase", [])
  for stage in ["actor-elbows", "supported-elbow"] {
    let row = test_current_pose_transport_current()
    let profile = get(row, txt("current_pose_commissioning"))
    let motors = get(row, txt("motors"))
    ignore(
      january_transport_validate_current_pose_profile(
        profile,
        motors,
        txt(stage),
      ),
    )
    for fault in ["knee", "other-leg", "scope", "digest", "stage"] {
      let sample = test_current_pose_transport_current()
      let p = get(sample, txt("current_pose_commissioning"))
      let m = get(sample, txt("motors"))
      match fault {
        "knee" => set(get(m, int(19L)), txt("pos"), real(0.0))
        "other-leg" => set(get(m, int(8L)), txt("pos"), real(-0.001))
        "scope" => set(p, txt("scope"), txt("other"))
        "digest" => set(p, txt("evidence_sha256"), txt("not-evidence"))
        _ => ()
      }
      under(call(testcase, "assertRaises", [built("AssertionError")]), _ => {
        ignore(
          january_transport_validate_current_pose_profile(
            p,
            m,
            if fault == "stage" {
              txt("elbow")
            } else {
              txt(stage)
            },
          ),
        )
      })
    }
  }
}
