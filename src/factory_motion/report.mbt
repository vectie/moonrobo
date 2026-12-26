///|
/// Screen a Factory 01 transfer job using floor-frame millimetres.
/// The result carries simulated estimates only, never a motion permit.
///
/// ```mbt check
/// test {
///   let job : Json = {
///     "schema": "moonsuite.factory.job.v1",
///     "factory_id": "factory-01",
///     "product_id": "t2-compute",
///     "revision": "rev-n",
///     "board_mm": [122, 111.5, 1.6],
///     "payload_kg": 1,
///     "cases": [
///       {
///         "id": "transfer",
///         "layout": "standard",
///         "platform": "manual",
///         "wrist_mm": 0,
///         "yaw_deg": 60,
///         "pick_mm": [260, 300, 800],
///         "place_mm": [400, 150, 800],
///       },
///     ],
///   }
///   assert_true(@factory_motion.evaluate(job) is { "released": false, .. })
/// }
/// ```
pub fn evaluate(data : Json) -> Json raise {
  let job = decode(data)
  let populated = data is { "population": "populated", .. }
  let cases = job.cases.map(c => {
    if populated {
      let rejected = trial(0)
      rejected.reason = "pickup_unverified"
      rejected.output(c)
    } else {
      evaluate_case(job, c)
    }
  })
  {
    "schema": "moonsuite.factory.motion.v1",
    "factory_id": job.factory_id,
    "product_id": job.product_id,
    "revision": job.revision,
    "population": if populated {
      "populated"
    } else {
      "bare"
    },
    "payload_kg": job.payload_kg,
    "board_mm": job.board_mm,
    "evidence_kind": "simulation",
    "measured": false,
    "released": false,
    "method": "moonrobo.factory01.transfer.v1",
    "scope": "Centre pickup of an aligned board, 45 mm lift, place and reverse return. Sampled static screen only. Equality at an assumed joint limit passes with zero angular reserve.",
    "unverified": [
      "cup_seal", "dynamic_response", "continuous_collision", "full_body", "self_collision",
      "joint_limit_reserve", "wiring", "assembly_contact", "physical_operation",
    ],
    "samples_per_transfer": 3 * INTERVALS + 1,
    "side_grasp_study": side_grasp(),
    "cases": cases,
  }
}
