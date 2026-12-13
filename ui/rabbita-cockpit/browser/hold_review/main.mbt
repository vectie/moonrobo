///|
using @host {type V, v, prop, number, same, obj, merge, then_value}

///|
let api_bindings : V = obj([])

///|
fn hold_review() -> V {
  let shadow : V = obj([
    ("active_ms", prop(prop(api_bindings, "dependency_0"), "active_ms")),
    (
      "independent_position_feedback_audit_passed",
      prop(
        prop(api_bindings, "dependency_0"),
        "independent_position_feedback_audit_passed",
      ),
    ),
    (
      "command_writers_created",
      prop(prop(api_bindings, "dependency_0"), "command_writers_created"),
    ),
    (
      "powered_takeover_qualified",
      prop(prop(api_bindings, "dependency_0"), "powered_takeover_qualified"),
    ),
    ("sha256", prop(prop(api_bindings, "dependency_0"), "sha256")),
  ])
  let trial : V = obj([
    (
      "requested_active_ms",
      prop(prop(api_bindings, "dependency_1"), "requested_active_ms"),
    ),
    (
      "wire_duration_ms",
      prop(prop(api_bindings, "dependency_1"), "wire_duration_ms"),
    ),
    (
      "hold_completed",
      prop(prop(api_bindings, "dependency_1"), "hold_completed"),
    ),
    (
      "automatic_retry_performed",
      prop(prop(api_bindings, "dependency_1"), "automatic_retry_performed"),
    ),
    (
      "guard_stop_reason",
      prop(prop(api_bindings, "dependency_1"), "guard_stop_reason"),
    ),
    (
      "powered_takeover_qualified",
      prop(prop(api_bindings, "dependency_1"), "powered_takeover_qualified"),
    ),
    (
      "successful_hold_handback_receipt_issued",
      prop(
        prop(api_bindings, "dependency_1"),
        "successful_hold_handback_receipt_issued",
      ),
    ),
    ("sha256", prop(prop(api_bindings, "dependency_1"), "sha256")),
  ])
  let reproduced : V = then_value(
    then_value(
      then_value(
        then_value(
          then_value(
            then_value(
              then_value(
                then_value(
                  then_value(
                    then_value(
                      then_value(
                        v(
                          same(
                            prop(
                              prop(api_bindings, "dependency_0"),
                              "active_ms",
                            ),
                            v(15000),
                          ),
                        ),
                        () => {
                          v(
                            same(
                              prop(
                                prop(api_bindings, "dependency_0"),
                                "independent_position_feedback_audit_passed",
                              ),
                              v(true),
                            ),
                          )
                        },
                      ),
                      () => {
                        v(
                          same(
                            prop(
                              prop(api_bindings, "dependency_0"),
                              "command_writers_created",
                            ),
                            v(false),
                          ),
                        )
                      },
                    ),
                    () => {
                      v(
                        same(
                          prop(
                            prop(api_bindings, "dependency_0"),
                            "powered_takeover_qualified",
                          ),
                          v(false),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(
                      same(
                        prop(
                          prop(api_bindings, "dependency_1"),
                          "requested_active_ms",
                        ),
                        v(1000),
                      ),
                    )
                  },
                ),
                () => {
                  v(
                    number(
                      prop(
                        prop(api_bindings, "dependency_1"),
                        "wire_duration_ms",
                      ),
                    ) >
                    0.0,
                  )
                },
              ),
              () => {
                v(
                  number(
                    prop(prop(api_bindings, "dependency_1"), "wire_duration_ms"),
                  ) <
                  number(
                    prop(
                      prop(api_bindings, "dependency_1"),
                      "requested_active_ms",
                    ),
                  ),
                )
              },
            ),
            () => {
              v(
                same(
                  prop(prop(api_bindings, "dependency_1"), "hold_completed"),
                  v(false),
                ),
              )
            },
          ),
          () => {
            v(
              same(
                prop(prop(api_bindings, "dependency_1"), "guard_stop_reason"),
                v("stationary joint outside tolerance"),
              ),
            )
          },
        ),
        () => {
          v(
            same(
              prop(
                prop(api_bindings, "dependency_1"),
                "automatic_retry_performed",
              ),
              v(false),
            ),
          )
        },
      ),
      () => {
        v(
          same(
            prop(
              prop(api_bindings, "dependency_1"),
              "powered_takeover_qualified",
            ),
            v(false),
          ),
        )
      },
    ),
    () => {
      v(
        same(
          prop(
            prop(api_bindings, "dependency_1"),
            "successful_hold_handback_receipt_issued",
          ),
          v(false),
        ),
      )
    },
  )
  return obj([
    ("issue", v("e1-hold-leg-drift")),
    ("owner", v("controls")),
    ("reopen", v("Review offline drift and handback evidence")),
    ("date", v("2026-11-23")),
    ("shadow", shadow),
    ("trial", trial),
    ("reproduced", reproduced),
    ("expected", v("Shadow does not establish physical takeover")),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("holdReview", v(hold_review))])
}
