///|
async fn native_contract(id : String) -> Unit {
  match id {
    "data.resampling"
    | "data.duplicates"
    | "data.bootstrap"
    | "data.manifest"
    | "data.reference_only" => native_data_contract(id)
    "isaac.solver" => protocol_solver()
    "isaac.joint_order" => protocol_joint_order()
    "isaac.transition" => protocol_transition()
    "isaac.evaluation" => protocol_evaluation()
    "isaac.resume" => protocol_resume()
    "isaac.context" => protocol_context()
    "isaac.raw_action" => protocol_raw_action()
    "isaac.episode_context" => protocol_episode_context()
    "isaac.missing" =>
      assert_true(
        (Ok(
          @gpu_native.load(
            "/nonexistent/native-test-adapter", "/nonexistent/native-test-bundle",
            "missing-asset",
          ),
        ) catch {
          error => Err(error)
        })
        is Err(_),
      )
    _ => fail("unknown native contract")
  }
}

///|
async test "data resampling velocity goals and end bins" {
  native_contract("data.resampling")
}

///|
async test "data duplicate bin update order and exact checkpoint" {
  native_contract("data.duplicates")
}

///|
async test "data timeout bootstrap and terminal" {
  native_contract("data.bootstrap")
}

///|
async test "data manifest source SHA and split identity" {
  native_contract("data.manifest")
}

///|
async test "data reference-only export does not invoke FK" {
  native_contract("data.reference_only")
}

///|
async test "Isaac pinned solver protocol" {
  native_contract("isaac.solver")
}

///|
async test "Isaac joint order before state access" {
  native_contract("isaac.joint_order")
}

///|
async test "Isaac missing optional runtime rejects load" {
  native_contract("isaac.missing")
}

///|
async test "Isaac pre-reset transition and timeout" {
  native_contract("isaac.transition")
}

///|
async test "Isaac evaluation view and replica accounting" {
  native_contract("isaac.evaluation")
}

///|
async test "Isaac warm resume refill and collision identity" {
  native_contract("isaac.resume")
}

///|
async test "Isaac context COM friction and offset resampling" {
  native_contract("isaac.context")
}

///|
async test "Isaac raw evaluation action" {
  native_contract("isaac.raw_action")
}

///|
async test "Isaac episode context indexed reset" {
  native_contract("isaac.episode_context")
}

///|
test "fixture tensors reject narrowing overflow fractions and false dtype labels" {
  tensor_valid("rng.calls", array([1, 3], [2.0, 64.0, 0.0], dtype="<i8"))
  for
    invalid in [
      array([1], [-1.0], dtype="|u1"),
      array([1], [256.0], dtype="|u1"),
      array([1], [0.5], dtype="<i4"),
      array([1], [2147483648.0], dtype="<i4"),
      array([1], [2.0], dtype="|b1"),
      array([1], [9007199254740992.0], dtype="<i8"),
      array([1], [0.1], dtype="<f4"),
    ] {
    assert_true(
      (Ok(tensor_valid("fixed", invalid)) catch { error => Err(error) })
      is Err(_),
    )
  }
}

///|
test "original thresholds remain exact for weights and restore original allclose for Isaac" {
  assert_eq(
    tolerance("learning.world8", "weights_after.wm.net.0.weight"),
    (0.0, 0.0),
  )
  assert_eq(
    tolerance("learning.policy32", "optimizer_after.pi.enc.0.weight.exp_avg"),
    (0.0, 0.0),
  )
  assert_eq(tolerance("isaac.transition", "target"), (1.0e-8, 1.0e-5))
  assert_eq(tolerance("isaac.transition", "out.xi"), (1.0e-8, 1.0e-5))
  assert_eq(tolerance("isaac.raw_action", "target"), (1.0e-8, 1.0e-5))
}
