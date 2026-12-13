///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  opt,
  call,
  invoke,
  make,
  put,
  lookup,
  truthy,
  string,
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  spread,
  fallback,
  coalesce,
  then_value,
  default_value,
  optional_method,
  optional_lookup,
  type_name,
  wait,
  promise,
  scalar,
  throw_value,
  wrap_exception,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let k_api : Ref[V] = Ref(undef())

///|
let k_slug : Ref[V] = Ref(undef())

///|
let k_portable_bytes : Ref[V] = Ref(undef())

///|
fn compare_designs(left : V, right : V) -> V {
  let rows : V = sequence([])
  let row : V = v((group : V, label : V, a : V, b : V) => {
    call(rows, "push", [
      obj([
        ("group", group),
        ("label", label),
        ("left", coalesce(a, () => v("(absent)"))),
        ("right", coalesce(b, () => v("(absent)"))),
        ("changed", v(!same(a, b))),
      ]),
    ])
  })
  for i = v(0)
      truthy(
       v(
         number(i) <
         number(
           call(global_value("Math"), "max", [
             prop(prop(left, "task_loop"), "length"),
             prop(prop(right, "task_loop"), "length"),
           ]),
         ),
       ),
     )
      i = v(number(i) + 1.0) {
    invoke(row, [
      v("Task loop"),
      v("Step " + string(combine(i, v(1)))),
      lookup(prop(left, "task_loop"), i),
      lookup(prop(right, "task_loop"), i),
    ])
    |> ignore
  }
  for
    element_752 in entries(
      sequence([
        sequence([
          v("Mechanisms"),
          prop(left, "mechanisms"),
          prop(right, "mechanisms"),
          v("kind"),
        ]),
        sequence([
          v("Scenarios"),
          prop(prop(left, "validation"), "scenarios"),
          prop(prop(right, "validation"), "scenarios"),
          v("expected"),
        ]),
      ]),
    ) {
    let group_752 : V = element_752
    let group : V = opt(group_752, "0")
    let a : V = opt(group_752, "1")
    let b : V = opt(group_752, "2")
    let field : V = opt(group_752, "3")
    let ids : V = call(
      sequence(
        spread([
          v(
            call(global_value("Array"), "from", [
              make(global_value("Set"), [
                call(
                  sequence(
                    spread([
                      v(call(global_value("Array"), "from", [a])),
                      v(call(global_value("Array"), "from", [b])),
                    ]).cast(),
                  ),
                  "map",
                  [v((item : V) => prop(item, "id"))],
                ),
              ]),
            ]),
          ),
        ]).cast(),
      ),
      "sort",
      [],
    )
    for id in entries(ids) {
      invoke(row, [
        group,
        id,
        optional_lookup(
          call(a, "find", [v((item : V) => v(same(prop(item, "id"), id)))]),
          field,
        ),
        optional_lookup(
          call(b, "find", [v((item : V) => v(same(prop(item, "id"), id)))]),
          field,
        ),
      ])
      |> ignore
    }
  }
  for limit in entries(sequence([v("min"), v("max")])) {
    invoke(row, [
      v("Speed (m/s)"),
      limit,
      lookup(prop(prop(left, "constraints"), "commanded_speed_mps"), limit),
      lookup(prop(prop(right, "constraints"), "commanded_speed_mps"), limit),
    ])
    |> ignore
  }
  return rows
}

///|
fn design_fields(design : V) -> V {
  return obj([
    ("id", prop(design, "design_id")),
    ("revision", prop(design, "revision")),
    (
      "name",
      fallback(prop(prop(design, "mission"), "name"), () => {
        prop(design, "design_id")
      }),
    ),
    ("steps", call(prop(design, "task_loop"), "join", [v("\n")])),
    (
      "mechanisms",
      call(
        call(prop(design, "mechanisms"), "map", [
          v((m : V) => {
            v(string(prop(m, "id")) + " | " + string(prop(m, "kind")))
          }),
        ]),
        "join",
        [v("\n")],
      ),
    ),
    (
      "scenarios",
      call(
        call(prop(prop(design, "validation"), "scenarios"), "map", [
          v((s : V) => {
            v(string(prop(s, "id")) + " | " + string(prop(s, "expected")))
          }),
        ]),
        "join",
        [v("\n")],
      ),
    ),
    (
      "min",
      invoke(global_value("String"), [
        prop(prop(prop(design, "constraints"), "commanded_speed_mps"), "min"),
      ]),
    ),
    (
      "max",
      invoke(global_value("String"), [
        prop(prop(prop(design, "constraints"), "commanded_speed_mps"), "max"),
      ]),
    ),
  ])
}

///|
fn lossless_fields(design : V) -> V {
  if truthy(
      fallback(
        v(
          !same(v(type_name(opt(prop(design, "mission"), "name"))), v("string")),
        ),
        () => {
          call(make(global_value("RegExp"), [v("[\\r\\n]"), v("")]), "test", [
            prop(prop(design, "mission"), "name"),
          ])
        },
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("The display name cannot round-trip through the single-line editor."),
      ]),
    )
  }
  let values : V = design_fields(design)
  let normalized : V = merge([obj([]), values, obj([])])
  for key in entries(sequence([v("steps"), v("mechanisms"), v("scenarios")])) {
    put(
      normalized,
      string(key),
      call(lookup(normalized, key), "replace", [
        make(global_value("RegExp"), [v("\\r\\n?"), v("g")]),
        v("\n"),
      ]),
    )
    |> ignore
  }
  let roundtrip : V = parse_design_fields(normalized)
  let mut same_value : V = undef()
  same_value = v((a : V, b : V) => {
    if truthy(
        fallback(
          fallback(fallback(v(same(a, absent)), () => v(same(b, absent))), () => {
            v(!same(v(type_name(a)), v("object")))
          }),
          () => v(!same(v(type_name(b)), v("object"))),
        ),
      ) {
      return v(same(a, b))
    }
    if truthy(
        v(
          !same(
            call(global_value("Array"), "isArray", [a]),
            call(global_value("Array"), "isArray", [b]),
          ),
        ),
      ) {
      return v(false)
    }
    let keys : V = call(call(global_value("Object"), "keys", [a]), "sort", [])
    let other : V = call(call(global_value("Object"), "keys", [b]), "sort", [])
    return then_value(
      v(
        same(
          call(global_value("JSON"), "stringify", [keys]),
          call(global_value("JSON"), "stringify", [other]),
        ),
      ),
      () => {
        call(keys, "every", [
          v((key : V) => invoke(same_value, [lookup(a, key), lookup(b, key)])),
        ])
      },
    )
  })
  if truthy(v(!truthy(invoke(same_value, [roundtrip, design])))) {
    return throw_value(
      make(global_value("Error"), [
        v(
          "This design contains unsupported fields or values that cannot round-trip losslessly through the editor. Its source has been kept unchanged.",
        ),
      ]),
    )
  }
  return values
}

///|
fn reuse_design_items(current : V, source : V, selection : V) -> V {
  if truthy(
      fallback(
        fallback(
          v(!same(opt(source, "contract_id"), v("moonsuite.robot-design.v1"))),
          () => {
            v(
              !same(
                opt(prop(source, "mission"), "authority"),
                v("digital-only"),
              ),
            )
          },
        ),
        () => {
          v(
            !same(
              opt(prop(source, "mission"), "robot_class"),
              v("excavation-haul-rover"),
            ),
          )
        },
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("Reuse requires an inspected supported digital-only concept."),
      ]),
    )
  }
  let keys : V = sequence([v("mechanisms"), v("scenarios")])
  if truthy(
      fallback(
        fallback(
          fallback(
            fallback(v(!truthy(selection)), () => {
              v(!same(v(type_name(selection)), v("object")))
            }),
            () => call(global_value("Array"), "isArray", [selection]),
          ),
          () => {
            call(call(global_value("Object"), "keys", [selection]), "some", [
              v((key : V) => v(!truthy(call(keys, "includes", [key])))),
            ])
          },
        ),
        () => {
          call(keys, "some", [
            v((key : V) => {
              fallback(
                fallback(
                  v(
                    !truthy(
                      call(global_value("Array"), "isArray", [
                        lookup(selection, key),
                      ]),
                    ),
                  ),
                  () => {
                    call(lookup(selection, key), "some", [
                      v((id : V) => v(!same(v(type_name(id)), v("string")))),
                    ])
                  },
                ),
                () => {
                  v(
                    !same(
                      prop(
                        make(global_value("Set"), [lookup(selection, key)]),
                        "size",
                      ),
                      prop(lookup(selection, key), "length"),
                    ),
                  )
                },
              )
            }),
          ])
        },
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("Choose unique source mechanism and scenario IDs."),
      ]),
    )
  }
  if truthy(
      then_value(v(!truthy(prop(prop(selection, "mechanisms"), "length"))), () => {
        v(!truthy(prop(prop(selection, "scenarios"), "length")))
      }),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("Select at least one source mechanism or scenario to reuse."),
      ]),
    )
  }
  let combined : V = parse_design_fields(lossless_fields(current))
  for
    element_3964 in entries(
      sequence([
        sequence([
          v("mechanisms"),
          prop(combined, "mechanisms"),
          prop(source, "mechanisms"),
        ]),
        sequence([
          v("scenarios"),
          prop(prop(combined, "validation"), "scenarios"),
          prop(prop(source, "validation"), "scenarios"),
        ]),
      ]),
    ) {
    let group_3964 : V = element_3964
    let key : V = opt(group_3964, "0")
    let existing : V = opt(group_3964, "1")
    let available : V = opt(group_3964, "2")
    if truthy(
        v(
          number(
            combine(
              prop(existing, "length"),
              prop(lookup(selection, key), "length"),
            ),
          ) >
          12.0,
        ),
      ) {
      return throw_value(
        make(global_value("Error"), [
          v(
            "Combined " +
            string(key) +
            " exceed the 12-item limit. Select fewer items or edit the current design first.",
          ),
        ]),
      )
    }
    let additions : V = call(lookup(selection, key), "map", [
      v((id : V) => {
        let item : V = call(available, "find", [
          v((item : V) => v(same(prop(item, "id"), id))),
        ])
        if truthy(v(!truthy(item))) {
          return throw_value(
            make(global_value("Error"), [
              v(
                "Selected " +
                string(key) +
                " item " +
                string(id) +
                " is absent from the inspected source.",
              ),
            ]),
          )
        }
        if truthy(
            call(existing, "some", [
              v((item : V) => v(same(prop(item, "id"), id))),
            ]),
          ) {
          return throw_value(
            make(global_value("Error"), [
              v(
                "Conflicting " +
                string(key) +
                " ID " +
                string(id) +
                " already exists in the current design. Remove it from the selection or explicitly edit the current ID before previewing again.",
              ),
            ]),
          )
        }
        return if truthy(v(same(key, v("mechanisms")))) {
          obj([("id", prop(item, "id")), ("kind", prop(item, "kind"))])
        } else {
          obj([("id", prop(item, "id")), ("expected", prop(item, "expected"))])
        }
      }),
    ])
    call(
      existing,
      "push",
      spread([v(call(global_value("Array"), "from", [additions]))]).cast(),
    )
    |> ignore
  }
  lossless_fields(combined) |> ignore
  return combined
}

///|
fn verify_view(view : V, id : V, revision : V) -> V {
  promise(() => {
    if truthy(
        @host.checked(() => {
          fallback(
            fallback(
              fallback(
                fallback(
                  fallback(v(!truthy(opt(view, "draft"))), () => {
                    v(
                      !same(
                        prop(prop(view, "draft"), "contract_id"),
                        v("moonrobo.design-draft.v1"),
                      ),
                    )
                  }),
                  () => v(!same(prop(prop(view, "draft"), "design_id"), id)),
                ),
                () => v(!same(prop(prop(view, "draft"), "revision"), revision)),
              ),
              () => v(!same(prop(view, "physical_execution_allowed"), v(false))),
            ),
            () => {
              v(
                !truthy(
                  call(
                    sequence([v("draft"), v("built"), v("unconfirmed")]),
                    "includes",
                    [prop(view, "state")],
                  ),
                ),
              )
            },
          )
        }),
      ) {
      return @host.reject(
        make(global_value("Error"), [
          v("The host returned a different or unsupported design revision."),
        ]),
      )
    }
    if truthy(
        v(
          !same(
            wait(() => digest(prop(prop(view, "draft"), "design_text"), undef())),
            prop(prop(view, "draft"), "design_digest"),
          ),
        ),
      ) {
      return @host.reject(
        make(global_value("Error"), [
          v("The saved draft digest did not match its exact text."),
        ]),
      )
    }
    let design : V = @host.checked(() => {
      call(global_value("JSON"), "parse", [
        prop(prop(view, "draft"), "design_text"),
      ])
    })
    if truthy(
        fallback(
          fallback(
            fallback(
              fallback(
                v(
                  !same(
                    prop(design, "contract_id"),
                    v("moonsuite.robot-design.v1"),
                  ),
                ),
                () => v(!same(prop(design, "design_id"), id)),
              ),
              () => v(!same(prop(design, "revision"), revision)),
            ),
            () => {
              v(
                !same(
                  opt(prop(design, "mission"), "authority"),
                  v("digital-only"),
                ),
              )
            },
          ),
          () => {
            v(
              !same(
                opt(prop(design, "mission"), "robot_class"),
                v("excavation-haul-rover"),
              ),
            )
          },
        ),
      ) {
      return @host.reject(
        make(global_value("Error"), [
          v("The saved design identity or class is unsupported."),
        ]),
      )
    }
    let group_5805 : V = design
    let steps : V = prop(group_5805, "task_loop")
    let mechanisms : V = prop(group_5805, "mechanisms")
    let validation : V = prop(group_5805, "validation")
    let constraints : V = prop(group_5805, "constraints")
    let scenarios : V = opt(validation, "scenarios")
    let speed : V = opt(constraints, "commanded_speed_mps")
    let nonempty : V = v((value : V) => {
      then_value(v(same(v(type_name(value)), v("string"))), () => {
        v(scalar(call(value, "trim", []), "length") > 0.0)
      })
    })
    if truthy(
        @host.checked(() => {
          fallback(
            fallback(
              fallback(
                fallback(
                  fallback(
                    fallback(
                      fallback(
                        fallback(
                          fallback(
                            fallback(
                              fallback(
                                fallback(
                                  fallback(
                                    fallback(
                                      fallback(
                                        fallback(
                                          fallback(
                                            fallback(
                                              v(
                                                !truthy(
                                                  call(
                                                    global_value("Array"),
                                                    "isArray",
                                                    [steps],
                                                  ),
                                                ),
                                              ),
                                              () => {
                                                v(scalar(steps, "length") < 4.0)
                                              },
                                            ),
                                            () => {
                                              v(scalar(steps, "length") > 24.0)
                                            },
                                          ),
                                          () => {
                                            v(
                                              !truthy(
                                                call(steps, "every", [nonempty]),
                                              ),
                                            )
                                          },
                                        ),
                                        () => {
                                          v(
                                            !truthy(
                                              call(
                                                global_value("Array"),
                                                "isArray",
                                                [mechanisms],
                                              ),
                                            ),
                                          )
                                        },
                                      ),
                                      () => {
                                        v(scalar(mechanisms, "length") < 3.0)
                                      },
                                    ),
                                    () => v(scalar(mechanisms, "length") > 12.0),
                                  ),
                                  () => {
                                    call(mechanisms, "some", [
                                      v((item : V) => {
                                        fallback(
                                          fallback(
                                            v(
                                              !same(
                                                v(type_name(opt(item, "id"))),
                                                v("string"),
                                              ),
                                            ),
                                            () => {
                                              v(
                                                !truthy(
                                                  call(k_slug.val, "test", [
                                                    prop(item, "id"),
                                                  ]),
                                                ),
                                              )
                                            },
                                          ),
                                          () => {
                                            v(
                                              !truthy(
                                                invoke(nonempty, [
                                                  opt(item, "kind"),
                                                ]),
                                              ),
                                            )
                                          },
                                        )
                                      }),
                                    ])
                                  },
                                ),
                                () => {
                                  v(
                                    !same(
                                      prop(
                                        make(global_value("Set"), [
                                          call(mechanisms, "map", [
                                            v((item : V) => prop(item, "id")),
                                          ]),
                                        ]),
                                        "size",
                                      ),
                                      prop(mechanisms, "length"),
                                    ),
                                  )
                                },
                              ),
                              () => {
                                v(
                                  !truthy(
                                    call(global_value("Array"), "isArray", [
                                      scenarios,
                                    ]),
                                  ),
                                )
                              },
                            ),
                            () => v(scalar(scenarios, "length") < 3.0),
                          ),
                          () => v(scalar(scenarios, "length") > 12.0),
                        ),
                        () => {
                          call(scenarios, "some", [
                            v((item : V) => {
                              fallback(
                                v(!truthy(invoke(nonempty, [opt(item, "id")]))),
                                () => {
                                  v(
                                    !truthy(
                                      invoke(nonempty, [opt(item, "expected")]),
                                    ),
                                  )
                                },
                              )
                            }),
                          ])
                        },
                      ),
                      () => {
                        v(
                          !same(
                            prop(
                              make(global_value("Set"), [
                                call(scenarios, "map", [
                                  v((item : V) => prop(item, "id")),
                                ]),
                              ]),
                              "size",
                            ),
                            prop(scenarios, "length"),
                          ),
                        )
                      },
                    ),
                    () => {
                      v(
                        !truthy(
                          call(global_value("Number"), "isFinite", [
                            opt(speed, "min"),
                          ]),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(
                      !truthy(
                        call(global_value("Number"), "isFinite", [
                          opt(speed, "max"),
                        ]),
                      ),
                    )
                  },
                ),
                () => v(number(prop(speed, "min")) <= 0.0),
              ),
              () => v(number(prop(speed, "max")) < number(prop(speed, "min"))),
            ),
            () => v(number(prop(speed, "max")) > 0.5),
          )
        }),
      ) {
      return @host.reject(
        make(global_value("Error"), [
          v("Saved design fields are incomplete or outside workbench bounds."),
        ]),
      )
    }
    let packet : V = if truthy(v(same(prop(view, "state"), v("built")))) {
      wait(() => inspect_simulation_input(prop(view, "package"), id, revision))
    } else {
      absent
    }
    if truthy(
        @host.checked(() => {
          then_value(packet, () => {
            v(
              !same(
                opt(
                  call(prop(packet, "sources"), "find", [
                    v((source : V) => {
                      v(
                        same(
                          prop(source, "artifact_ref"),
                          prop(packet, "design_ref"),
                        ),
                      )
                    }),
                  ]),
                  "text",
                ),
                prop(prop(view, "draft"), "design_text"),
              ),
            )
          })
        }),
      ) {
      return @host.reject(
        make(global_value("Error"), [
          v("The built package design does not match the saved draft."),
        ]),
      )
    }
    return obj([("design", design), ("packet", packet)])
  })
}

///|
fn excavation_draft() -> V {
  return obj([
    ("contract_id", v("moonsuite.robot-design.v1")),
    ("design_id", v("excavation-haul")),
    ("revision", v("r1")),
    (
      "mission",
      obj([
        ("name", v("Excavation and haul concept")),
        ("authority", v("digital-only")),
        ("robot_class", v("excavation-haul-rover")),
      ]),
    ),
    (
      "task_loop",
      sequence([
        v("Excavate a bounded scoop"),
        v("Load the payload bed"),
        v("Haul to the delivery area"),
        v("Dump and return to safe hold"),
      ]),
    ),
    (
      "mechanisms",
      sequence([
        obj([("id", v("excavator")), ("kind", v("scoop"))]),
        obj([("id", v("payload-bed")), ("kind", v("tipping-bed"))]),
        obj([("id", v("mobility")), ("kind", v("wheeled"))]),
      ]),
    ),
    (
      "validation",
      obj([
        (
          "scenarios",
          sequence([
            obj([
              ("id", v("nominal-cycle")),
              ("expected", v("Delivery completes within declared bounds")),
            ]),
            obj([
              ("id", v("hazard-stop")),
              ("expected", v("Motion stops when the hazard is detected")),
            ]),
            obj([
              ("id", v("low-energy-return")),
              ("expected", v("The declared energy reserve is preserved")),
            ]),
          ]),
        ),
      ]),
    ),
    (
      "constraints",
      obj([("commanded_speed_mps", obj([("min", v(0.01)), ("max", v(0.1))]))]),
    ),
  ])
}

///|
fn parse_design_fields(values : V) -> V {
  let lines : V = v((text : V) => {
    call(
      call(call(text, "split", [v("\n")]), "map", [
        v((line : V) => call(line, "trim", [])),
      ]),
      "filter",
      [global_value("Boolean")],
    )
  })
  let pairs : V = v((text : V, second : V) => {
    call(invoke(lines, [text]), "map", [
      v((line : V) => {
        let split : V = call(line, "indexOf", [v("|")])
        if truthy(
            fallback(v(number(split) < 1.0), () => {
              v(
                !truthy(
                  call(call(line, "slice", [combine(split, v(1))]), "trim", []),
                ),
              )
            }),
          ) {
          return throw_value(
            make(global_value("Error"), [
              v("Use one ID | " + string(second) + " pair per line."),
            ]),
          )
        }
        return obj([
          ("id", call(call(line, "slice", [v(0), split]), "trim", [])),
          (
            string(second),
            call(call(line, "slice", [combine(split, v(1))]), "trim", []),
          ),
        ])
      }),
    ])
  })
  if truthy(
      fallback(v(!truthy(call(k_slug.val, "test", [prop(values, "id")]))), () => {
        v(!truthy(call(k_slug.val, "test", [prop(values, "revision")])))
      }),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v(
          "Use lowercase letters, numbers, hyphens or underscores for the design ID and revision (1–64 characters).",
        ),
      ]),
    )
  }
  let steps : V = invoke(lines, [prop(values, "steps")])
  let mechanisms : V = invoke(pairs, [prop(values, "mechanisms"), v("kind")])
  let scenarios : V = invoke(pairs, [prop(values, "scenarios"), v("expected")])
  if truthy(
      fallback(v(scalar(steps, "length") < 4.0), () => {
        v(scalar(steps, "length") > 24.0)
      }),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("Enter 4–24 task-loop steps, one per line."),
      ]),
    )
  }
  if truthy(
      fallback(
        fallback(
          fallback(v(scalar(mechanisms, "length") < 3.0), () => {
            v(scalar(mechanisms, "length") > 12.0)
          }),
          () => {
            call(mechanisms, "some", [
              v((m : V) => v(!truthy(call(k_slug.val, "test", [prop(m, "id")])))),
            ])
          },
        ),
        () => {
          v(
            !same(
              prop(
                make(global_value("Set"), [
                  call(mechanisms, "map", [v((m : V) => prop(m, "id"))]),
                ]),
                "size",
              ),
              prop(mechanisms, "length"),
            ),
          )
        },
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("Enter 3–12 mechanisms with unique lowercase IDs."),
      ]),
    )
  }
  if truthy(
      fallback(
        fallback(v(scalar(scenarios, "length") < 3.0), () => {
          v(scalar(scenarios, "length") > 12.0)
        }),
        () => {
          v(
            !same(
              prop(
                make(global_value("Set"), [
                  call(scenarios, "map", [v((s : V) => prop(s, "id"))]),
                ]),
                "size",
              ),
              prop(scenarios, "length"),
            ),
          )
        },
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("Enter 3–12 scenarios with unique IDs and expected outcomes."),
      ]),
    )
  }
  let min : V = invoke(global_value("Number"), [prop(values, "min")])
  let max : V = invoke(global_value("Number"), [prop(values, "max")])
  if truthy(
      fallback(
        fallback(
          fallback(
            fallback(
              v(!truthy(call(global_value("Number"), "isFinite", [min]))),
              () => v(!truthy(call(global_value("Number"), "isFinite", [max]))),
            ),
            () => v(number(min) <= 0.0),
          ),
          () => v(number(max) < number(min)),
        ),
        () => v(number(max) > 0.5),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("Speed limits require 0 < minimum ≤ maximum ≤ 0.5 m/s."),
      ]),
    )
  }
  return obj([
    ("contract_id", v("moonsuite.robot-design.v1")),
    ("design_id", prop(values, "id")),
    ("revision", prop(values, "revision")),
    (
      "mission",
      obj([
        (
          "name",
          fallback(call(prop(values, "name"), "trim", []), () => {
            prop(values, "id")
          }),
        ),
        ("authority", v("digital-only")),
        ("robot_class", v("excavation-haul-rover")),
      ]),
    ),
    ("task_loop", steps),
    ("mechanisms", mechanisms),
    ("validation", obj([("scenarios", scenarios)])),
    (
      "constraints",
      obj([("commanded_speed_mps", obj([("min", min), ("max", max)]))]),
    ),
  ])
}

///|
fn digest(text : V, arg_1 : V) -> V {
  promise(() => {
    let crypto : V = default_value(arg_1, () => {
      prop(global_value("globalThis"), "crypto")
    })
    let bytes : V = wait(() => {
      call(prop(crypto, "subtle"), "digest", [
        v("SHA-256"),
        call(make(global_value("TextEncoder"), []), "encode", [text]),
      ])
    })
    return @host.checked(() => {
      combine(
        v("sha256:"),
        call(
          call(
            sequence(
              spread([
                v(
                  call(global_value("Array"), "from", [
                    make(global_value("Uint8Array"), [bytes]),
                  ]),
                ),
              ]).cast(),
            ),
            "map",
            [
              v((byte : V) => {
                call(call(byte, "toString", [v(16)]), "padStart", [v(2), v("0")])
              }),
            ],
          ),
          "join",
          [v("")],
        ),
      )
    })
  })
}

///|
fn inspect_simulation_input(envelope : V, id : V, revision : V) -> V {
  promise(() => {
    if truthy(
        {
          let condition = fallback(
            v(
              !same(
                opt(envelope, "contract_id"),
                v("moonrobo.simulation-input-envelope.v1"),
              ),
            ),
            () => {
              v(
                !same(v(type_name(prop(envelope, "package_json"))), v("string")),
              )
            },
          )
          if truthy(condition) {
            condition
          } else {
            v(
              !same(
                wait(() => digest(prop(envelope, "package_json"), undef())),
                prop(envelope, "package_digest"),
              ),
            )
          }
        },
      ) {
      return @host.reject(
        make(global_value("Error"), [
          v("The simulation-input package digest could not be verified."),
        ]),
      )
    }
    let packet : V = @host.checked(() => {
      call(global_value("JSON"), "parse", [prop(envelope, "package_json")])
    })
    if truthy(
        fallback(
          fallback(
            fallback(
              fallback(
                v(
                  !same(
                    prop(packet, "contract_id"),
                    v("moonrobo.simulation-input.v1"),
                  ),
                ),
                () => v(!same(prop(packet, "design_id"), id)),
              ),
              () => v(!same(prop(packet, "revision"), revision)),
            ),
            () => v(!same(prop(packet, "physical_execution_allowed"), v(false))),
          ),
          () => v(!same(prop(packet, "review_required"), v(true))),
        ),
      ) {
      return @host.reject(
        make(global_value("Error"), [
          v("The simulation-input package identity or authority is wrong."),
        ]),
      )
    }
    let root : V = v("books/" + string(id) + "/" + string(revision))
    let files : V = sequence([
      v("robot.json"),
      v("model/robot.urdf"),
      v("bridge/bridge.json"),
      v("safety/policy.json"),
      v("design/robot-design.json"),
      v("design/build-receipt.json"),
      v("design/validation-receipt.json"),
      v("design/integration-receipt.json"),
    ])
    if truthy(
        @host.checked(() => {
          fallback(
            fallback(
              v(
                !truthy(
                  call(global_value("Array"), "isArray", [
                    prop(packet, "sources"),
                  ]),
                ),
              ),
              () => {
                v(
                  !same(
                    prop(prop(packet, "sources"), "length"),
                    prop(files, "length"),
                  ),
                )
              },
            ),
            () => {
              v(
                !same(
                  prop(
                    make(global_value("Set"), [
                      call(prop(packet, "sources"), "map", [
                        v((s : V) => prop(s, "artifact_ref")),
                      ]),
                    ]),
                    "size",
                  ),
                  prop(files, "length"),
                ),
              )
            },
          )
        }),
      ) {
      return @host.reject(
        make(global_value("Error"), [
          v("The package source list is incomplete or duplicated."),
        ]),
      )
    }
    for file in entries(files) {
      let source : V = @host.checked(() => {
        call(prop(packet, "sources"), "find", [
          v((item : V) => {
            v(
              same(
                prop(item, "artifact_ref"),
                v(string(root) + "/" + string(file)),
              ),
            )
          }),
        ])
      })
      if truthy(
          {
            let condition = fallback(v(!truthy(source)), () => {
              v(!same(v(type_name(prop(source, "text"))), v("string")))
            })
            if truthy(condition) {
              condition
            } else {
              v(
                !same(
                  prop(source, "digest"),
                  wait(() => digest(prop(source, "text"), undef())),
                ),
              )
            }
          },
        ) {
        return @host.reject(
          make(global_value("Error"), [
            v("Source digest mismatch: " + string(file)),
          ]),
        )
      }
    }
    let binding : V = prop(packet, "robot_artifact")
    if truthy(
        fallback(
          fallback(
            fallback(
              fallback(
                fallback(v(!truthy(binding)), () => {
                  v(!same(prop(binding, "robot_id"), id))
                }),
                () => v(!same(prop(binding, "robot_revision"), revision)),
              ),
              () => v(!same(prop(binding, "artifact_root"), root)),
            ),
            () => {
              v(!same(prop(binding, "physical_transport_enabled"), v(false)))
            },
          ),
          () => v(!same(prop(binding, "validation_status"), v("accepted"))),
        ),
      ) {
      return @host.reject(
        make(global_value("Error"), [v("The robot artifact binding is wrong.")]),
      )
    }
    for
      element_11895 in entries(
        sequence([
          sequence([
            v("robot_json_path"),
            v("robot_json_sha256"),
            v("robot.json"),
          ]),
          sequence([
            v("robot_urdf_path"),
            v("robot_urdf_sha256"),
            v("model/robot.urdf"),
          ]),
          sequence([
            v("validation_receipt_path"),
            v("validation_receipt_sha256"),
            v("design/validation-receipt.json"),
          ]),
        ]),
      ) {
      let group_11895 : V = element_11895
      let path : V = opt(group_11895, "0")
      let hash : V = opt(group_11895, "1")
      let file : V = opt(group_11895, "2")
      if truthy(
          @host.checked(() => {
            fallback(v(!same(lookup(binding, path), file)), () => {
              v(
                !same(
                  lookup(binding, hash),
                  call(
                    prop(
                      call(prop(packet, "sources"), "find", [
                        v((s : V) => {
                          v(
                            same(
                              prop(s, "artifact_ref"),
                              v(string(root) + "/" + string(file)),
                            ),
                          )
                        }),
                      ]),
                      "digest",
                    ),
                    "slice",
                    [v(7)],
                  ),
                ),
              )
            })
          }),
        ) {
        return @host.reject(
          make(global_value("Error"), [
            v("Robot source binding mismatch: " + string(file)),
          ]),
        )
      }
    }
    if truthy(
        fallback(
          fallback(
            v(
              !same(
                prop(binding, "bridge_config_path"),
                v("bridge/bridge.json"),
              ),
            ),
            () => {
              v(
                !same(
                  prop(packet, "design_ref"),
                  v(string(root) + "/design/robot-design.json"),
                ),
              )
            },
          ),
          () => {
            v(
              !same(
                prop(packet, "integration_receipt_ref"),
                v(string(root) + "/design/integration-receipt.json"),
              ),
            )
          },
        ),
      ) {
      return @host.reject(
        make(global_value("Error"), [
          v("Package references do not match the selected revision."),
        ]),
      )
    }
    return packet
  })
}

///|
fn inspect_portable_concept(text : V) -> V {
  promise(() => {
    if truthy(
        @host.checked(() => {
          fallback(v(!same(v(type_name(text)), v("string"))), () => {
            v(
              number(
                prop(
                  call(make(global_value("TextEncoder"), []), "encode", [text]),
                  "byteLength",
                ),
              ) >
              number(k_portable_bytes.val),
            )
          })
        }),
      ) {
      return @host.reject(
        make(global_value("Error"), [
          v("Choose a simulation-input JSON file no larger than 2 MiB."),
        ]),
      )
    }
    let mut envelope : V = undef()
    let mut identity : V = undef()
    let attempted = wrap_async(() => {
      @host.checked(() => {
        envelope = call(global_value("JSON"), "parse", [text])
        envelope
      })
      |> ignore
      @host.checked(() => {
        identity = call(global_value("JSON"), "parse", [
          opt(envelope, "package_json"),
        ])
        identity
      })
      |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        ignore(thrown)
        return @host.reject(
          make(global_value("Error"), [
            v("Choose a valid exported simulation-input envelope JSON file."),
          ]),
        )
      }
    }
    if truthy(
        @host.checked(() => {
          fallback(
            fallback(
              fallback(
                v(!same(v(type_name(opt(identity, "design_id"))), v("string"))),
                () => {
                  v(
                    !truthy(
                      call(k_slug.val, "test", [prop(identity, "design_id")]),
                    ),
                  )
                },
              ),
              () => {
                v(!same(v(type_name(opt(identity, "revision"))), v("string")))
              },
            ),
            () => {
              v(!truthy(call(k_slug.val, "test", [prop(identity, "revision")])))
            },
          )
        }),
      ) {
      return @host.reject(
        make(global_value("Error"), [
          v(
            "The portable source design ID and revision must be lowercase slugs.",
          ),
        ]),
      )
    }
    let packet : V = wait(() => {
      inspect_simulation_input(
        envelope,
        prop(identity, "design_id"),
        prop(identity, "revision"),
      )
    })
    let embedded : V = @host.checked(() => {
      call(prop(packet, "sources"), "find", [
        v((source : V) => {
          v(same(prop(source, "artifact_ref"), prop(packet, "design_ref")))
        }),
      ])
    })
    let design : V = @host.checked(() => {
      call(global_value("JSON"), "parse", [prop(embedded, "text")])
    })
    if truthy(
        fallback(
          fallback(
            fallback(
              fallback(
                v(
                  !same(
                    opt(design, "contract_id"),
                    v("moonsuite.robot-design.v1"),
                  ),
                ),
                () => {
                  v(!same(prop(design, "design_id"), prop(packet, "design_id")))
                },
              ),
              () => v(!same(prop(design, "revision"), prop(packet, "revision"))),
            ),
            () => {
              v(
                !same(
                  opt(prop(design, "mission"), "authority"),
                  v("digital-only"),
                ),
              )
            },
          ),
          () => {
            v(
              !same(
                opt(prop(design, "mission"), "robot_class"),
                v("excavation-haul-rover"),
              ),
            )
          },
        ),
      ) {
      return @host.reject(
        make(global_value("Error"), [
          v(
            "The embedded design identity, authority or robot class does not match the supported portable concept.",
          ),
        ]),
      )
    }
    let attempted = wrap_async(() => {
      @host.checked(() => lossless_fields(design)) |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        return @host.reject(
          make(global_value("Error"), [
            v(
              "Portable concept is not losslessly editable: " +
              string(prop(error_value, "message")),
            ),
          ]),
        )
      }
    }
    return @host.checked(() => {
      obj([
        ("design", design),
        (
          "source",
          obj([
            ("design_id", prop(packet, "design_id")),
            ("revision", prop(packet, "revision")),
            ("design_ref", prop(packet, "design_ref")),
            ("design_digest", prop(embedded, "digest")),
            ("package_digest", prop(envelope, "package_digest")),
            (
              "verified_sources",
              call(prop(packet, "sources"), "map", [
                v((arg_0 : V) => {
                  let group_14399 : V = arg_0
                  let artifact_ref : V = prop(group_14399, "artifact_ref")
                  let digest : V = prop(group_14399, "digest")
                  obj([("artifact_ref", artifact_ref), ("digest", digest)])
                }),
              ]),
            ),
          ]),
        ),
      ])
    })
  })
}

///|
fn download_simulation_input(
  envelope : V,
  id : V,
  revision : V,
  arg_3 : V,
  arg_4 : V,
) -> V {
  let document : V = default_value(arg_3, () => {
    prop(global_value("globalThis"), "document")
  })
  let url : V = default_value(arg_4, () => {
    prop(global_value("globalThis"), "URL")
  })
  let href : V = call(url, "createObjectURL", [
    make(global_value("Blob"), [
      sequence([
        combine(
          call(global_value("JSON"), "stringify", [envelope, absent, v(2)]),
          v("\n"),
        ),
      ]),
      obj([("type", v("application/json"))]),
    ]),
  ])
  let link : V = call(document, "createElement", [v("a")])
  put(link, "href", href) |> ignore
  put(
    link,
    "download",
    v(
      "moonrobo-" +
      string(
        call(id, "replace", [
          make(global_value("RegExp"), [v("[^a-z0-9_-]"), v("g")]),
          v("_"),
        ]),
      ) +
      "-" +
      string(
        call(revision, "replace", [
          make(global_value("RegExp"), [v("[^a-z0-9_-]"), v("g")]),
          v("_"),
        ]),
      ) +
      "-simulation-input.json",
    ),
  )
  |> ignore
  call(prop(document, "body"), "appendChild", [link]) |> ignore
  let attempted = wrap_exception(() => {
    call(link, "click", []) |> ignore
    fallthrough
  })
  call(link, "remove", []) |> ignore
  call(url, "revokeObjectURL", [href]) |> ignore
  match attempted {
    Ok(value) => if !same(value, fallthrough) { return value }
    Err(thrown) => return throw_value(thrown)
  }
  undef()
}

///|
let k_panel : Ref[V] = Ref(undef())

///|
fn mount_design_workbench(arg_0 : V) -> V {
  let uncertain : V = make(global_value("Set"), [])
  let group_23223 : V = default_value(arg_0, () => obj([]))
  let root : V = prop(group_23223, "root")
  let dialog : V = prop(group_23223, "dialog")
  let launcher : V = prop(group_23223, "launcher")
  let host_url : V = default_value(prop(group_23223, "hostUrl"), () => v(""))
  let fetch_impl : V = default_value(prop(group_23223, "fetchImpl"), () => {
    invoke(v(@host.collect_args), [
      v((args : V) => {
        call(
          global_value("globalThis"),
          "fetch",
          spread([v(call(global_value("Array"), "from", [args]))]).cast(),
        )
      }),
    ])
  })
  let now : V = default_value(prop(group_23223, "now"), () => {
    v(() => call(make(global_value("Date"), []), "toISOString", []))
  })
  let download : V = default_value(prop(group_23223, "download"), () => {
    v(download_simulation_input)
  })
  let confirm_replace : V = default_value(prop(group_23223, "confirmReplace"), () => {
    v((text : V) => {
      invoke(prop(prop(api_bindings, "dependency_0"), "askToDiscard"), [
        prop(root, "ownerDocument"),
        text,
      ])
    })
  })
  if truthy(
      fallback(fallback(v(!truthy(root)), () => v(!truthy(dialog))), () => {
        v(!truthy(launcher))
      }),
    ) {
    return absent
  }
  put(root, "innerHTML", k_panel.val) |> ignore
  let el : V = v((id : V) => {
    call(root, "querySelector", [v("#dw-" + string(id))])
  })
  let field_ids : V = sequence([
    v("id"),
    v("revision"),
    v("name"),
    v("steps"),
    v("mechanisms"),
    v("scenarios"),
    v("min"),
    v("max"),
  ])
  let fields : V = call(global_value("Object"), "fromEntries", [
    call(field_ids, "map", [v((id : V) => sequence([id, invoke(el, [id])]))]),
  ])
  let action_ids : V = sequence([
    v("template"),
    v("open"),
    v("save"),
    v("build"),
    v("export"),
    v("catalogue"),
    v("compare"),
    v("fork"),
    v("reuse-preview"),
    v("reuse-apply"),
    v("portable-inspect"),
    v("portable-preview"),
    v("portable-apply"),
  ])
  let mut saved : V = absent
  let mut busy : V = v(false)
  let mut busy_mutation : V = v(false)
  let mut generation : V = v(0)
  let mut last_task : V = call(global_value("Promise"), "resolve", [])
  let mut dirty : V = v(true)
  let mut entries_value : V = sequence([])
  let mut inspected : V = absent
  let mut reuse_preview : V = absent
  let mut portable : V = absent
  let mut portable_preview : V = absent
  let mut rehearsal : V = absent
  let library_key : V = v((entry : V) => {
    v(string(prop(entry, "design_id")) + "/" + string(prop(entry, "revision")))
  })
  let entry_for : V = v((side : V) => {
    call(entries_value, "find", [
      v((entry : V) => {
        then_value(
          v(
            same(
              invoke(library_key, [entry]),
              prop(invoke(el, [side]), "value"),
            ),
          ),
          () => prop(entry, "selectable"),
        )
      }),
    ])
  })
  let read_fields : V = v(() => {
    call(global_value("Object"), "fromEntries", [
      call(field_ids, "map", [
        v((id : V) => {
          sequence([id, call(prop(lookup(fields, id), "value"), "trim", [])])
        }),
      ]),
    ])
  })
  let clear_portable_preview : V = v((arg_0 : V) => {
    let text : V = default_value(arg_0, () => {
      v(
        "Choose the local identity and preview again before replacing the editor.",
      )
    })
    ({
      portable_preview = absent
      portable_preview
    })
    |> ignore
    put(invoke(el, [v("portable-result")]), "textContent", v("")) |> ignore
    put(invoke(el, [v("portable-status")]), "textContent", text) |> ignore
    undef()
  })
  let clear_portable : V = v((text : V) => {
    ({
      portable = absent
      portable
    })
    |> ignore
    put(invoke(el, [v("portable-source")]), "textContent", v("")) |> ignore
    invoke(clear_portable_preview, [text]) |> ignore
    undef()
  })
  let editable_snapshot : V = v(() => {
    call(global_value("JSON"), "stringify", [
      call(field_ids, "map", [v((id : V) => prop(lookup(fields, id), "value"))]),
    ])
  })
  let portable_target : V = v(() => {
    obj([
      ("id", call(prop(invoke(el, [v("portable-id")]), "value"), "trim", [])),
      (
        "revision",
        call(prop(invoke(el, [v("portable-revision")]), "value"), "trim", []),
      ),
    ])
  })
  let portable_design : V = v(() => {
    if truthy(v(!truthy(portable))) {
      return throw_value(
        make(global_value("Error"), [v("Inspect a local concept file first.")]),
      )
    }
    if truthy(
        v(
          !same(
            prop(portable, "file"),
            optional_lookup(
              prop(invoke(el, [v("portable-file")]), "files"),
              v(0),
            ),
          ),
        ),
      ) {
      return throw_value(
        make(global_value("Error"), [
          v("The selected file changed. Inspect it before previewing again."),
        ]),
      )
    }
    let group_25300 : V = invoke(portable_target, [])
    let id : V = prop(group_25300, "id")
    let revision : V = prop(group_25300, "revision")
    if truthy(
        fallback(v(!truthy(call(k_slug.val, "test", [id]))), () => {
          v(!truthy(call(k_slug.val, "test", [revision])))
        }),
      ) {
      return throw_value(
        make(global_value("Error"), [
          v(
            "Choose a local design ID and revision using lowercase slugs (1–64 characters).",
          ),
        ]),
      )
    }
    if truthy(
        then_value(v(same(id, prop(prop(portable, "source"), "design_id"))), () => {
          v(same(revision, prop(prop(portable, "source"), "revision")))
        }),
      ) {
      return throw_value(
        make(global_value("Error"), [
          v(
            "Choose a new local ID/revision pair, different from the portable source.",
          ),
        ]),
      )
    }
    if truthy(
        fallback(
          fallback(
            call(entries_value, "some", [
              v((entry : V) => {
                then_value(v(same(prop(entry, "design_id"), id)), () => {
                  v(same(prop(entry, "revision"), revision))
                })
              }),
            ]),
            () => {
              then_value(v(same(opt(opt(saved, "draft"), "design_id"), id)), () => {
                v(same(opt(opt(saved, "draft"), "revision"), revision))
              })
            },
          ),
          () => call(uncertain, "has", [v(string(id) + "/" + string(revision))]),
        ),
      ) {
      return throw_value(
        make(global_value("Error"), [
          v(
            "That local revision is already known or unconfirmed. Choose an unused local ID/revision pair.",
          ),
        ]),
      )
    }
    return parse_design_fields(
      merge([
        obj([]),
        lossless_fields(prop(portable, "design")),
        obj([("id", id), ("revision", revision)]),
      ]),
    )
  })
  let clear_reuse : V = v((arg_0 : V) => {
    let text : V = default_value(arg_0, () => {
      v(
        "Selection or editable fields changed. Preview the selected items again.",
      )
    })
    ({
      reuse_preview = absent
      reuse_preview
    })
    |> ignore
    put(invoke(el, [v("reuse-result")]), "textContent", v("")) |> ignore
    put(invoke(el, [v("reuse-status")]), "textContent", text) |> ignore
    undef()
  })
  let reuse_source : V = v(() => {
    optional_lookup(
      inspected,
      fallback(prop(invoke(el, [v("reuse-source")]), "value"), () => v("left")),
    )
  })
  let reuse_selection : V = v(() => {
    let group : V = fallback(prop(invoke(el, [v("reuse-group")]), "value"), () => {
      v("both")
    })
    if truthy(
        v(
          !truthy(
            call(
              sequence([v("both"), v("mechanisms"), v("scenarios")]),
              "includes",
              [group],
            ),
          ),
        ),
      ) {
      return throw_value(
        make(global_value("Error"), [v("Choose a supported source group.")]),
      )
    }
    return call(global_value("Object"), "fromEntries", [
      call(sequence([v("mechanisms"), v("scenarios")]), "map", [
        v((key : V) => {
          sequence([
            key,
            if truthy(
                then_value(v(!same(group, v("both"))), () => {
                  v(!same(group, key))
                }),
              ) {
              sequence([])
            } else {
              call(
                call(global_value("Array"), "from", [
                  prop(
                    invoke(el, [combine(v("reuse-"), key)]),
                    "selectedOptions",
                  ),
                ]),
                "map",
                [v((option : V) => prop(option, "value"))],
              )
            },
          ])
        }),
      ]),
    ])
  })
  let fill_reuse_choices : V = v(() => {
    invoke(clear_reuse, [
      v(
        "Choose source items to add, then preview the combined editable design.",
      ),
    ])
    |> ignore
    let source : V = invoke(reuse_source, [])
    let document : V = fallback(prop(root, "ownerDocument"), () => {
      prop(global_value("globalThis"), "document")
    })
    for
      element_26968 in entries(
        sequence([
          sequence([
            v("mechanisms"),
            opt(opt(source, "design"), "mechanisms"),
            v("kind"),
          ]),
          sequence([
            v("scenarios"),
            opt(opt(opt(source, "design"), "validation"), "scenarios"),
            v("expected"),
          ]),
        ]),
      ) {
      let group_26968 : V = element_26968
      let key : V = opt(group_26968, "0")
      let items : V = opt(group_26968, "1")
      let field : V = opt(group_26968, "2")
      let options : V = call(fallback(items, () => sequence([])), "map", [
        v((item : V) => {
          let option : V = call(document, "createElement", [v("option")])
          put(option, "value", prop(item, "id")) |> ignore
          put(
            option,
            "textContent",
            v(string(prop(item, "id")) + " | " + string(lookup(item, field))),
          )
          |> ignore
          put(option, "selected", v(false)) |> ignore
          return option
        }),
      ])
      call(
        invoke(el, [combine(v("reuse-"), key)]),
        "replaceChildren",
        spread([v(call(global_value("Array"), "from", [options]))]).cast(),
      )
      |> ignore
    }
    undef()
  })
  let clear_comparison : V = v(() => {
    ({
      inspected = absent
      inspected
    })
    |> ignore
    invoke(fill_reuse_choices, []) |> ignore
    for
      id in entries(
        sequence([
          v("left-summary"),
          v("right-summary"),
          v("diff-loop"),
          v("diff-mechanisms"),
          v("diff-scenarios"),
          v("diff-speed"),
        ]),
      ) {
      put(invoke(el, [id]), "textContent", v("")) |> ignore
    }
    put(
      invoke(el, [v("comparison-status")]),
      "textContent",
      v("Choose revisions, then inspect and compare."),
    )
    |> ignore
    undef()
  })
  let has_edits : V = v(() => {
    then_value(dirty, () => {
      call(
        sequence([
          v("name"),
          v("steps"),
          v("mechanisms"),
          v("scenarios"),
          v("min"),
          v("max"),
        ]),
        "some",
        [v((id : V) => v(!same(prop(lookup(fields, id), "value"), v(""))))],
      )
    })
  })
  let permit_replace : V = v(() => {
    invoke(confirm_replace, [
      v(
        "Replace your unsaved edits with this design? Saved revisions will stay unchanged.",
      ),
    ])
  })

  let key : V = v(() => {
    v(
      string(call(prop(prop(fields, "id"), "value"), "trim", [])) +
      "/" +
      string(call(prop(prop(fields, "revision"), "value"), "trim", [])),
    )
  })
  let message : V = v((text : V, arg_1 : V) => {
    let error_value : V = default_value(arg_1, () => v(false))
    put(invoke(el, [v("status")]), "textContent", text) |> ignore
    put(
      prop(invoke(el, [v("status")]), "dataset"),
      "error",
      invoke(global_value("String"), [error_value]),
    )
    |> ignore
    undef()
  })
  let current : V = v(() => {
    then_value(
      then_value(
        then_value(
          then_value(saved, () => {
            v(
              same(
                prop(prop(saved, "draft"), "design_id"),
                call(prop(prop(fields, "id"), "value"), "trim", []),
              ),
            )
          }),
          () => {
            v(
              same(
                prop(prop(saved, "draft"), "revision"),
                call(prop(prop(fields, "revision"), "value"), "trim", []),
              ),
            )
          },
        ),
        () => v(!truthy(dirty)),
      ),
      () => v(!truthy(call(uncertain, "has", [invoke(key, [])]))),
    )
  })
  let update : V = v(() => {
    for id in entries(action_ids) {
      put(invoke(el, [id]), "disabled", busy) |> ignore
    }
    for input in entries(call(global_value("Object"), "values", [fields])) {
      put(input, "disabled", busy) |> ignore
    }
    put(
      invoke(el, [v("save")]),
      "disabled",
      fallback(busy, () => call(uncertain, "has", [invoke(key, [])])),
    )
    |> ignore
    put(
      invoke(el, [v("build")]),
      "disabled",
      fallback(fallback(busy, () => v(!truthy(invoke(current, [])))), () => {
        v(!same(prop(saved, "state"), v("draft")))
      }),
    )
    |> ignore
    put(
      invoke(el, [v("export")]),
      "disabled",
      fallback(fallback(busy, () => v(!truthy(invoke(current, [])))), () => {
        v(!same(prop(saved, "state"), v("built")))
      }),
    )
    |> ignore
    put(
      invoke(el, [v("compare")]),
      "disabled",
      fallback(
        fallback(busy, () => v(!truthy(invoke(entry_for, [v("left")])))),
        () => v(!truthy(invoke(entry_for, [v("right")]))),
      ),
    )
    |> ignore
    put(
      invoke(el, [v("fork")]),
      "disabled",
      fallback(fallback(busy, () => v(!truthy(inspected))), () => {
        v(
          !truthy(
            lookup(
              inspected,
              fallback(prop(invoke(el, [v("fork-source")]), "value"), () => {
                v("left")
              }),
            ),
          ),
        )
      }),
    )
    |> ignore
    put(
      invoke(el, [v("reuse-preview")]),
      "disabled",
      fallback(busy, () => v(!truthy(invoke(reuse_source, [])))),
    )
    |> ignore
    put(
      invoke(el, [v("reuse-apply")]),
      "disabled",
      fallback(busy, () => v(!truthy(reuse_preview))),
    )
    |> ignore
    put(
      invoke(el, [v("portable-inspect")]),
      "disabled",
      fallback(busy, () => {
        v(
          !truthy(
            opt(prop(invoke(el, [v("portable-file")]), "files"), "length"),
          ),
        )
      }),
    )
    |> ignore
    put(
      invoke(el, [v("portable-preview")]),
      "disabled",
      fallback(busy, () => v(!truthy(portable))),
    )
    |> ignore
    put(
      invoke(el, [v("portable-apply")]),
      "disabled",
      fallback(busy, () => v(!truthy(portable_preview))),
    )
    |> ignore
    for
      id in entries(
        sequence([v("portable-file"), v("portable-id"), v("portable-revision")]),
      ) {
      put(invoke(el, [id]), "disabled", busy) |> ignore
    }
    for id in entries(sequence([v("reuse-source"), v("reuse-group")])) {
      put(
        invoke(el, [id]),
        "disabled",
        fallback(busy, () => v(!truthy(inspected))),
      )
      |> ignore
    }
    for key in entries(sequence([v("mechanisms"), v("scenarios")])) {
      put(
        invoke(el, [combine(v("reuse-"), key)]),
        "disabled",
        fallback(fallback(busy, () => v(!truthy(invoke(reuse_source, [])))), () => {
          then_value(
            v(
              !truthy(v(!truthy(prop(invoke(el, [v("reuse-group")]), "value")))),
            ),
            () => {
              v(
                !truthy(
                  call(sequence([v("both"), key]), "includes", [
                    prop(invoke(el, [v("reuse-group")]), "value"),
                  ]),
                ),
              )
            },
          )
        }),
      )
      |> ignore
    }
    for
      id in entries(
        sequence([v("left"), v("right"), v("fork-source"), v("fork-revision")]),
      ) {
      put(invoke(el, [id]), "disabled", busy) |> ignore
    }
    call(root, "setAttribute", [
      v("aria-busy"),
      invoke(global_value("String"), [busy]),
    ])
    |> ignore
    optional_method(rehearsal, "refresh", []) |> ignore
    undef()
  })
  let populate : V = v((design : V) => {
    optional_method(rehearsal, "invalidate", []) |> ignore
    let values : V = lossless_fields(design)
    invoke(clear_reuse, []) |> ignore
    invoke(clear_portable_preview, []) |> ignore
    for
      element_29908 in entries(
        call(global_value("Object"), "entries", [values]),
      ) {
      let group_29908 : V = element_29908
      let id : V = opt(group_29908, "0")
      let value : V = opt(group_29908, "1")
      put(lookup(fields, id), "value", value) |> ignore
    }
    undef()
  })
  let mut invalidate : V = undef()
  invalidate = v(() => {
    invoke(clear_reuse, []) |> ignore
    invoke(clear_portable_preview, []) |> ignore
    optional_method(rehearsal, "invalidate", []) |> ignore
    ({
      saved = absent
      saved
    })
    |> ignore
    ({
      dirty = v(true)
      dirty
    })
    |> ignore
    put(
      invoke(el, [v("state")]),
      "textContent",
      v("Unsaved or unconfirmed selection"),
    )
    |> ignore
    put(
      invoke(el, [v("preview")]),
      "textContent",
      v("Re-open or save this draft before building."),
    )
    |> ignore
    put(
      invoke(el, [v("export-status")]),
      "textContent",
      v("No export for this selection."),
    )
    |> ignore
    undef()
  })
  let show_editable_copy : V = v((design : V) => {
    invoke(populate, [design]) |> ignore
    invoke(invalidate, []) |> ignore
    invoke(prop(prop(api_bindings, "dependency_2"), "selectToolTab"), [
      root,
      v("dw-panel-design"),
    ])
    |> ignore
    optional_method(invoke(el, [v("tab-design")]), "focus", [
      obj([("preventScroll", v(true))]),
    ])
    |> ignore
    put(dialog, "scrollTop", v(0)) |> ignore
    undef()
  })
  let display : V = v((view : V, id : V, revision : V, token : V) => {
    promise(() => {
      let group_30571 : V = wait(() => verify_view(view, id, revision))
      let design : V = prop(group_30571, "design")
      let packet : V = prop(group_30571, "packet")
      if truthy(v(!same(token, generation))) {
        return v(false)
      }
      @host.checked(() => invoke(populate, [design])) |> ignore
      @host.checked(() => {
        saved = view
        saved
      })
      |> ignore
      @host.checked(() => {
        dirty = v(false)
        dirty
      })
      |> ignore
      @host.checked(() => {
        call(uncertain, "delete", [v(string(id) + "/" + string(revision))])
      })
      |> ignore
      if truthy(v(same(prop(view, "state"), v("unconfirmed")))) {
        @host.checked(() => {
          call(uncertain, "add", [v(string(id) + "/" + string(revision))])
        })
        |> ignore
      }
      @host.checked(() => {
        put(
          invoke(el, [v("state")]),
          "textContent",
          v(
            string(id) +
            " / " +
            string(revision) +
            " · " +
            string(
              if truthy(v(same(prop(view, "state"), v("built")))) {
                v("artifact validation passed")
              } else {
                prop(view, "state")
              },
            ) +
            " · digital-only",
          ),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(el, [v("preview")]),
          "textContent",
          call(global_value("JSON"), "stringify", [
            if truthy(packet) {
              obj([
                ("design", design),
                (
                  "generated_sources",
                  call(prop(packet, "sources"), "map", [
                    v((arg_0 : V) => {
                      let group_31078 : V = arg_0
                      let artifact_ref : V = prop(group_31078, "artifact_ref")
                      let digest : V = prop(group_31078, "digest")
                      obj([("artifact_ref", artifact_ref), ("digest", digest)])
                    }),
                  ]),
                ),
                ("robot_artifact", prop(packet, "robot_artifact")),
                ("limitations", prop(packet, "limitations")),
              ])
            } else {
              design
            },
            absent,
            v(2),
          ]),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(el, [v("export-status")]),
          "textContent",
          if truthy(packet) {
            v(
              "Ready to export robot inputs. No mission simulation or physical readiness has been established.",
            )
          } else {
            v("Build a saved revision before exporting.")
          },
        )
      })
      |> ignore
      if truthy(v(same(prop(view, "state"), v("unconfirmed")))) {
        @host.checked(() => {
          invoke(message, [
            fallback(prop(view, "message"), () => {
              v(
                "Build outcome unconfirmed. Preserve this revision and use a new revision after review.",
              )
            }),
            v(true),
          ])
        })
        |> ignore
      }
      return v(true)
    })
  })
  let request : V = v((operation : V, body : V) => {
    promise(() => {
      let response : V = wait(() => {
        invoke(fetch_impl, [
          combine(
            combine(
              call(host_url, "replace", [
                make(global_value("RegExp"), [v("\\/$"), v("")]),
                v(""),
              ]),
              k_api.val,
            ),
            operation,
          ),
          obj([
            ("method", v("POST")),
            (
              "headers",
              obj([
                ("Accept", v("application/json")),
                ("Content-Type", v("application/json")),
              ]),
            ),
            ("cache", v("no-store")),
            ("body", call(global_value("JSON"), "stringify", [body])),
          ]),
        ])
      })
      let payload : V = wait(() => call(response, "json", []))
      if truthy(v(!truthy(prop(response, "ok")))) {
        return @host.reject(
          make(global_value("Error"), [
            fallback(
              fallback(opt(payload, "message"), () => {
                opt(opt(payload, "error"), "message")
              }),
              () => {
                v(
                  "Host rejected the request (HTTP " +
                  string(prop(response, "status")) +
                  ").",
                )
              },
            ),
          ]),
        )
      }
      return payload
    })
  })
  let run : V = v((action : V, arg_1 : V) => {
    let mutation : V = default_value(arg_1, () => v(false))
    if truthy(busy) {
      return last_task
    }
    ({
      busy = v(true)
      busy
    })
    |> ignore
    ({
      busy_mutation = mutation
      busy_mutation
    })
    |> ignore
    let token : V = {
      generation = combine(generation, v(1))
      generation
    }
    invoke(update, []) |> ignore
    ({
      last_task = call(
        call(
          call(call(global_value("Promise"), "resolve", []), "then", [
            v(() => invoke(action, [token])),
          ]),
          "catch",
          [
            v((error_value : V) => {
              if truthy(v(same(token, generation))) {
                invoke(message, [
                  fallback(prop(error_value, "message"), () => {
                    v("Request failed; your editable draft was kept.")
                  }),
                  v(true),
                ])
                |> ignore
              }
              undef()
            }),
          ],
        ),
        "finally",
        [
          v(() => {
            ({
              busy = v(false)
              busy
            })
            |> ignore
            invoke(update, []) |> ignore
            undef()
          }),
        ],
      )
      last_task
    })
    |> ignore
    return last_task
  })
  let selected : V = v(() => {
    let id : V = call(prop(prop(fields, "id"), "value"), "trim", [])
    let revision : V = call(prop(prop(fields, "revision"), "value"), "trim", [])
    if truthy(
        fallback(v(!truthy(call(k_slug.val, "test", [id]))), () => {
          v(!truthy(call(k_slug.val, "test", [revision])))
        }),
      ) {
      return throw_value(
        make(global_value("Error"), [
          v("Enter the design ID and revision as lowercase slugs first."),
        ]),
      )
    }
    return obj([("id", id), ("revision", revision)])
  })
  call(launcher, "addEventListener", [
    v("click"),
    v(() => {
      if truthy(v(!truthy(prop(dialog, "open")))) {
        call(dialog, "showModal", []) |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  let cancel_request : V = v(() => {
    invoke(clear_reuse, [
      v(
        "Panel closed or request interrupted. Preview selected reuse again before applying.",
      ),
    ])
    |> ignore
    invoke(clear_portable_preview, [
      v(
        "Panel closed or request interrupted. Preview the portable concept again before replacing fields.",
      ),
    ])
    |> ignore
    ({
      generation = combine(generation, v(1))
      generation
    })
    |> ignore
    if truthy(then_value(busy, () => busy_mutation)) {
      call(uncertain, "add", [invoke(key, [])]) |> ignore
      invoke(invalidate, []) |> ignore
    }
    if truthy(then_value(busy, () => v(!truthy(busy_mutation)))) {
      invoke(message, [
        v("Read-only request interrupted. Your editable fields were kept."),
      ])
      |> ignore
      if truthy(
          v(
            same(
              prop(invoke(el, [v("library-status")]), "textContent"),
              v("Reading saved design library…"),
            ),
          ),
        ) {
        put(
          invoke(el, [v("library-status")]),
          "textContent",
          v("Library refresh interrupted. Refresh again to inspect saved work."),
        )
        |> ignore
      }
    }
    invoke(update, []) |> ignore
    undef()
  })
  let mut close : V = undef()
  close = v(() => {
    optional_method(rehearsal, "pause", []) |> ignore
    invoke(cancel_request, []) |> ignore
    call(dialog, "close", []) |> ignore
    undef()
  })
  call(invoke(el, [v("close")]), "addEventListener", [v("click"), close])
  |> ignore
  call(dialog, "addEventListener", [v("cancel"), cancel_request]) |> ignore
  for input in entries(call(global_value("Object"), "values", [fields])) {
    call(input, "addEventListener", [
      v("input"),
      v(() => {
        ({
          generation = combine(generation, v(1))
          generation
        })
        |> ignore
        invoke(invalidate, []) |> ignore
        invoke(update, []) |> ignore
        undef()
      }),
    ])
    |> ignore
  }
  for side in entries(sequence([v("left"), v("right")])) {
    call(invoke(el, [side]), "addEventListener", [
      v("change"),
      v(() => {
        ({
          generation = combine(generation, v(1))
          generation
        })
        |> ignore
        invoke(clear_comparison, []) |> ignore
        invoke(update, []) |> ignore
        undef()
      }),
    ])
    |> ignore
  }
  call(invoke(el, [v("fork-source")]), "addEventListener", [v("change"), update])
  |> ignore
  call(invoke(el, [v("reuse-source")]), "addEventListener", [
    v("change"),
    v(() => {
      ({
        generation = combine(generation, v(1))
        generation
      })
      |> ignore
      invoke(fill_reuse_choices, []) |> ignore
      invoke(update, []) |> ignore
      undef()
    }),
  ])
  |> ignore
  for
    id in entries(
      sequence([v("reuse-group"), v("reuse-mechanisms"), v("reuse-scenarios")]),
    ) {
    call(invoke(el, [id]), "addEventListener", [
      v("change"),
      v(() => {
        ({
          generation = combine(generation, v(1))
          generation
        })
        |> ignore
        invoke(clear_reuse, []) |> ignore
        invoke(update, []) |> ignore
        undef()
      }),
    ])
    |> ignore
  }
  call(invoke(el, [v("portable-file")]), "addEventListener", [
    v("change"),
    v(() => {
      ({
        generation = combine(generation, v(1))
        generation
      })
      |> ignore
      invoke(clear_portable, [
        v(
          "File selection changed. Inspect the selected file before continuing.",
        ),
      ])
      |> ignore
      invoke(update, []) |> ignore
      undef()
    }),
  ])
  |> ignore
  for id in entries(sequence([v("portable-id"), v("portable-revision")])) {
    call(invoke(el, [id]), "addEventListener", [
      v("input"),
      v(() => {
        ({
          generation = combine(generation, v(1))
          generation
        })
        |> ignore
        invoke(clear_portable_preview, []) |> ignore
        invoke(update, []) |> ignore
        undef()
      }),
    ])
    |> ignore
  }
  call(invoke(el, [v("portable-inspect")]), "addEventListener", [
    v("click"),
    v(() => {
      invoke(run, [
        v((token : V) => {
          promise(() => {
            @host.checked(() => {
              invoke(clear_portable, [
                v("Inspecting the local file; nothing is uploaded or saved…"),
              ])
            })
            |> ignore
            let file : V = @host.checked(() => {
              optional_lookup(
                prop(invoke(el, [v("portable-file")]), "files"),
                v(0),
              )
            })
            let attempted = wrap_async(() => {
              if truthy(
                  @host.checked(() => {
                    fallback(
                      fallback(
                        fallback(
                          fallback(v(!truthy(file)), () => {
                            v(
                              !truthy(
                                call(global_value("Number"), "isFinite", [
                                  prop(file, "size"),
                                ]),
                              ),
                            )
                          }),
                          () => v(number(prop(file, "size")) < 1.0),
                        ),
                        () => {
                          v(
                            number(prop(file, "size")) >
                            number(k_portable_bytes.val),
                          )
                        },
                      ),
                      () => {
                        v(
                          !same(v(type_name(prop(file, "text"))), v("function")),
                        )
                      },
                    )
                  }),
                ) {
                return @host.reject(
                  make(global_value("Error"), [
                    v(
                      "Choose a nonempty simulation-input JSON file no larger than 2 MiB.",
                    ),
                  ]),
                )
              }
              let result_value : V = {
                let pending_item = inspect_portable_concept(
                  wait(() => call(file, "text", [])),
                )
                wait(() => pending_item)
              }
              if truthy(
                  @host.checked(() => {
                    fallback(v(!same(token, generation)), () => {
                      v(
                        !same(
                          file,
                          optional_lookup(
                            prop(invoke(el, [v("portable-file")]), "files"),
                            v(0),
                          ),
                        ),
                      )
                    })
                  }),
                ) {
                return undef()
              }
              @host.checked(() => {
                portable = merge([obj([]), result_value, obj([("file", file)])])
                portable
              })
              |> ignore
              @host.checked(() => {
                put(
                  invoke(el, [v("portable-source")]),
                  "textContent",
                  call(global_value("JSON"), "stringify", [
                    obj([
                      ("source", prop(result_value, "source")),
                      ("editable_design", prop(result_value, "design")),
                    ]),
                    absent,
                    v(2),
                  ]),
                )
              })
              |> ignore
              @host.checked(() => {
                invoke(clear_portable_preview, [
                  v(
                    "Source bytes and embedded design inspected. Choose a new local identity, then preview all replacement fields. No local readiness was established.",
                  ),
                ])
              })
              |> ignore
              @host.checked(() => {
                invoke(message, [
                  v(
                    "Portable concept inspected locally. Your editor was kept; nothing was saved or built.",
                  ),
                ])
              })
              |> ignore
              fallthrough
            })
            match attempted {
              Ok(value) => if !same(value, fallthrough) { return value }
              Err(thrown) => {
                let error_value = thrown
                if truthy(v(same(token, generation))) {
                  @host.checked(() => {
                    invoke(clear_portable, [
                      v(
                        "Portable concept rejected: " +
                        string(prop(error_value, "message")),
                      ),
                    ])
                  })
                  |> ignore
                }
                return @host.reject(error_value)
              }
            }
            undef()
          })
        }),
      ])
    }),
  ])
  |> ignore
  call(invoke(el, [v("portable-preview")]), "addEventListener", [
    v("click"),
    v(() => {
      if truthy(busy) {
        return undef()
      }
      invoke(clear_portable_preview, []) |> ignore
      let attempted = wrap_exception(() => {
        let design : V = invoke(portable_design, [])
        ({
          portable_preview = obj([
            ("source", portable),
            (
              "file",
              optional_lookup(
                prop(invoke(el, [v("portable-file")]), "files"),
                v(0),
              ),
            ),
            (
              "target",
              call(global_value("JSON"), "stringify", [
                invoke(portable_target, []),
              ]),
            ),
            ("values", invoke(editable_snapshot, [])),
            ("design", design),
          ])
          portable_preview
        })
        |> ignore
        put(
          invoke(el, [v("portable-result")]),
          "textContent",
          call(global_value("JSON"), "stringify", [
            obj([
              ("source", prop(portable, "source")),
              ("replacement_design", design),
            ]),
            absent,
            v(2),
          ]),
        )
        |> ignore
        put(
          invoke(el, [v("portable-status")]),
          "textContent",
          v(
            "Preview only: replace all editable fields with " +
            string(prop(design, "design_id")) +
            "/" +
            string(prop(design, "revision")) +
            ". Review the complete design before Replace. Nothing was saved or built.",
          ),
        )
        |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let error_value = thrown
          put(
            invoke(el, [v("portable-status")]),
            "textContent",
            v(
              "Portable preview unavailable: " +
              string(prop(error_value, "message")),
            ),
          )
          |> ignore
        }
      }
      invoke(update, []) |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(el, [v("portable-apply")]), "addEventListener", [
    v("click"),
    v(() => {
      promise(() => {
        if truthy(busy) {
          return undef()
        }
        let preview : V = portable_preview
        @host.checked(() => invoke(clear_portable_preview, [])) |> ignore
        let attempted = wrap_async(() => {
          if truthy(v(!truthy(preview))) {
            return @host.reject(
              make(global_value("Error"), [
                v("Preview the portable concept before replacing the editor."),
              ]),
            )
          }
          if truthy(
              @host.checked(() => {
                fallback(
                  fallback(
                    fallback(v(!same(prop(preview, "source"), portable)), () => {
                      v(
                        !same(
                          prop(preview, "file"),
                          optional_lookup(
                            prop(invoke(el, [v("portable-file")]), "files"),
                            v(0),
                          ),
                        ),
                      )
                    }),
                    () => {
                      v(
                        !same(
                          prop(preview, "target"),
                          call(global_value("JSON"), "stringify", [
                            invoke(portable_target, []),
                          ]),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(
                      !same(
                        prop(preview, "values"),
                        invoke(editable_snapshot, []),
                      ),
                    )
                  },
                )
              }),
            ) {
            return @host.reject(
              make(global_value("Error"), [
                v(
                  "The file, local identity or editable fields changed. Preview again.",
                ),
              ]),
            )
          }
          let design : V = @host.checked(() => invoke(portable_design, []))
          if truthy(
              @host.checked(() => {
                v(
                  !same(
                    call(global_value("JSON"), "stringify", [design]),
                    call(global_value("JSON"), "stringify", [
                      prop(preview, "design"),
                    ]),
                  ),
                )
              }),
            ) {
            return @host.reject(
              make(global_value("Error"), [
                v("The replacement design changed. Inspect and preview again."),
              ]),
            )
          }
          if truthy(
              {
                let condition = invoke(has_edits, [])
                if truthy(condition) {
                  v(!truthy(wait(() => invoke(permit_replace, []))))
                } else {
                  condition
                }
              },
            ) {
            @host.checked(() => {
              invoke(clear_portable_preview, [
                v(
                  "Replacement canceled. Your editor was kept. Preview again when ready.",
                ),
              ])
            })
            |> ignore
            @host.checked(() => invoke(update, [])) |> ignore
            return undef()
          }
          ({
            generation = combine(generation, v(1))
            generation
          })
          |> ignore
          @host.checked(() => invoke(show_editable_copy, [design])) |> ignore
          @host.checked(() => {
            put(
              invoke(el, [v("portable-status")]),
              "textContent",
              v(
                "Applied declarations from " +
                string(prop(prop(portable, "source"), "design_id")) +
                "/" +
                string(prop(prop(portable, "source"), "revision")) +
                " (" +
                string(prop(prop(portable, "source"), "design_digest")) +
                ") to editable " +
                string(prop(design, "design_id")) +
                "/" +
                string(prop(design, "revision")) +
                ". Save and build a fresh local revision separately; imported validation acceptance was not transferred.",
              ),
            )
          })
          |> ignore
          @host.checked(() => {
            invoke(message, [
              v(
                "Portable concept copied into the editor. Review and explicitly save the new revision. Nothing was saved or built.",
              ),
            ])
          })
          |> ignore
          fallthrough
        })
        match attempted {
          Ok(value) => if !same(value, fallthrough) { return value }
          Err(thrown) => {
            let error_value = thrown
            @host.checked(() => {
              put(
                invoke(el, [v("portable-status")]),
                "textContent",
                v(
                  "Portable concept not applied: " +
                  string(prop(error_value, "message")),
                ),
              )
            })
            |> ignore
          }
        }
        @host.checked(() => invoke(update, [])) |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  call(invoke(el, [v("catalogue")]), "addEventListener", [
    v("click"),
    v(() => {
      invoke(run, [
        v((token : V) => {
          promise(() => {
            let previous : V = @host.checked(() => {
              obj([
                ("left", prop(invoke(el, [v("left")]), "value")),
                ("right", prop(invoke(el, [v("right")]), "value")),
              ])
            })
            @host.checked(() => {
              entries_value = sequence([])
              entries_value
            })
            |> ignore
            @host.checked(() => invoke(clear_comparison, [])) |> ignore
            @host.checked(() => invoke(clear_portable_preview, [])) |> ignore
            @host.checked(() => invoke(update, [])) |> ignore
            @host.checked(() => {
              put(
                invoke(el, [v("library-status")]),
                "textContent",
                v("Reading saved design library…"),
              )
            })
            |> ignore
            @host.checked(() => {
              put(invoke(el, [v("library-issues")]), "textContent", v(""))
            })
            |> ignore
            let attempted = wrap_async(() => {
              let catalogue : V = wait(() => {
                invoke(request, [v("catalogue"), obj([])])
              })
              let states : V = sequence([
                v("draft"),
                v("built"),
                v("unconfirmed"),
                v("missing-draft"),
                v("corrupt-or-unreadable-draft"),
                v("invalid-name"),
                v("unreadable-design"),
              ])
              if truthy(
                  @host.checked(() => {
                    fallback(
                      fallback(
                        fallback(
                          fallback(
                            fallback(
                              fallback(
                                fallback(
                                  v(
                                    !same(
                                      opt(catalogue, "contract_id"),
                                      v("moonrobo.design-catalogue.v1"),
                                    ),
                                  ),
                                  () => {
                                    v(
                                      !same(
                                        prop(
                                          catalogue, "physical_execution_allowed",
                                        ),
                                        v(false),
                                      ),
                                    )
                                  },
                                ),
                                () => v(!same(prop(catalogue, "limit"), v(40))),
                              ),
                              () => {
                                v(
                                  !same(
                                    v(type_name(prop(catalogue, "truncated"))),
                                    v("boolean"),
                                  ),
                                )
                              },
                            ),
                            () => {
                              v(
                                !truthy(
                                  call(global_value("Array"), "isArray", [
                                    prop(catalogue, "entries"),
                                  ]),
                                ),
                              )
                            },
                          ),
                          () => {
                            v(
                              scalar(prop(catalogue, "entries"), "length") >
                              40.0,
                            )
                          },
                        ),
                        () => {
                          call(prop(catalogue, "entries"), "some", [
                            v((entry : V) => {
                              fallback(
                                fallback(
                                  fallback(
                                    fallback(
                                      fallback(
                                        fallback(
                                          fallback(
                                            fallback(v(!truthy(entry)), () => {
                                              v(
                                                !same(
                                                  v(
                                                    type_name(
                                                      prop(entry, "design_id"),
                                                    ),
                                                  ),
                                                  v("string"),
                                                ),
                                              )
                                            }),
                                            () => {
                                              v(
                                                !same(
                                                  v(
                                                    type_name(
                                                      prop(entry, "revision"),
                                                    ),
                                                  ),
                                                  v("string"),
                                                ),
                                              )
                                            },
                                          ),
                                          () => {
                                            v(
                                              !same(
                                                v(
                                                  type_name(prop(entry, "name")),
                                                ),
                                                v("string"),
                                              ),
                                            )
                                          },
                                        ),
                                        () => {
                                          v(
                                            !same(
                                              v(
                                                type_name(
                                                  prop(entry, "message"),
                                                ),
                                              ),
                                              v("string"),
                                            ),
                                          )
                                        },
                                      ),
                                      () => {
                                        v(
                                          !same(
                                            v(
                                              type_name(
                                                prop(entry, "recorded_at"),
                                              ),
                                            ),
                                            v("string"),
                                          ),
                                        )
                                      },
                                    ),
                                    () => {
                                      v(
                                        !truthy(
                                          call(states, "includes", [
                                            prop(entry, "state"),
                                          ]),
                                        ),
                                      )
                                    },
                                  ),
                                  () => {
                                    v(
                                      !same(
                                        v(type_name(prop(entry, "selectable"))),
                                        v("boolean"),
                                      ),
                                    )
                                  },
                                ),
                                () => {
                                  then_value(prop(entry, "selectable"), () => {
                                    fallback(
                                      fallback(
                                        fallback(
                                          v(
                                            !truthy(
                                              call(k_slug.val, "test", [
                                                prop(entry, "design_id"),
                                              ]),
                                            ),
                                          ),
                                          () => {
                                            v(
                                              !truthy(
                                                call(k_slug.val, "test", [
                                                  prop(entry, "revision"),
                                                ]),
                                              ),
                                            )
                                          },
                                        ),
                                        () => {
                                          v(
                                            !truthy(
                                              call(
                                                sequence([
                                                  v("draft"),
                                                  v("built"),
                                                  v("unconfirmed"),
                                                ]),
                                                "includes",
                                                [prop(entry, "state")],
                                              ),
                                            ),
                                          )
                                        },
                                      ),
                                      () => {
                                        v(
                                          !truthy(
                                            call(
                                              make(global_value("RegExp"), [
                                                v("^sha256:[0-9a-f]{64}$"),
                                                v(""),
                                              ]),
                                              "test",
                                              [prop(entry, "design_digest")],
                                            ),
                                          ),
                                        )
                                      },
                                    )
                                  })
                                },
                              )
                            }),
                          ])
                        },
                      ),
                      () => {
                        v(
                          !same(
                            prop(
                              make(global_value("Set"), [
                                call(prop(catalogue, "entries"), "map", [
                                  library_key,
                                ]),
                              ]),
                              "size",
                            ),
                            prop(prop(catalogue, "entries"), "length"),
                          ),
                        )
                      },
                    )
                  }),
                ) {
                return @host.reject(
                  make(global_value("Error"), [
                    v(
                      "The host returned an unsupported saved-design catalogue.",
                    ),
                  ]),
                )
              }
              if truthy(v(!same(token, generation))) {
                return undef()
              }
              @host.checked(() => {
                entries_value = prop(catalogue, "entries")
                entries_value
              })
              |> ignore
              let document : V = fallback(prop(root, "ownerDocument"), () => {
                prop(global_value("globalThis"), "document")
              })
              for side in entries(sequence([v("left"), v("right")])) {
                let option : V = @host.checked(() => {
                  call(document, "createElement", [v("option")])
                })
                @host.checked(() => put(option, "value", v(""))) |> ignore
                @host.checked(() => {
                  put(option, "textContent", v("Choose a saved revision"))
                })
                |> ignore
                let options : V = sequence([option])
                for entry in entries(entries_value) {
                  let option : V = @host.checked(() => {
                    call(document, "createElement", [v("option")])
                  })
                  @host.checked(() => {
                    put(option, "value", invoke(library_key, [entry]))
                  })
                  |> ignore
                  @host.checked(() => {
                    put(
                      option,
                      "textContent",
                      v(
                        string(prop(entry, "name")) +
                        " · " +
                        string(prop(entry, "design_id")) +
                        " / " +
                        string(
                          fallback(prop(entry, "revision"), () => {
                            v("(no revision)")
                          }),
                        ) +
                        " · " +
                        string(prop(entry, "state")),
                      ),
                    )
                  })
                  |> ignore
                  @host.checked(() => {
                    put(
                      option,
                      "disabled",
                      v(!truthy(prop(entry, "selectable"))),
                    )
                  })
                  |> ignore
                  @host.checked(() => call(options, "push", [option])) |> ignore
                }
                @host.checked(() => {
                  call(
                    invoke(el, [side]),
                    "replaceChildren",
                    spread([v(call(global_value("Array"), "from", [options]))]).cast(),
                  )
                })
                |> ignore
                @host.checked(() => {
                  put(
                    invoke(el, [side]),
                    "value",
                    if truthy(
                        call(entries_value, "some", [
                          v((entry : V) => {
                            then_value(prop(entry, "selectable"), () => {
                              v(
                                same(
                                  invoke(library_key, [entry]),
                                  lookup(previous, side),
                                ),
                              )
                            })
                          }),
                        ]),
                      ) {
                      lookup(previous, side)
                    } else {
                      v("")
                    },
                  )
                })
                |> ignore
              }
              @host.checked(() => {
                put(
                  invoke(el, [v("library-issues")]),
                  "textContent",
                  call(
                    call(
                      call(entries_value, "filter", [
                        v((entry : V) => prop(entry, "message")),
                      ]),
                      "map",
                      [
                        v((entry : V) => {
                          v(
                            string(invoke(library_key, [entry])) +
                            " · " +
                            string(prop(entry, "message")),
                          )
                        }),
                      ],
                    ),
                    "join",
                    [v("\n")],
                  ),
                )
              })
              |> ignore
              @host.checked(() => {
                put(
                  invoke(el, [v("library-status")]),
                  "textContent",
                  v(
                    string(
                      if truthy(prop(entries_value, "length")) {
                        v(
                          string(prop(entries_value, "length")) +
                          " saved entries shown.",
                        )
                      } else if truthy(prop(catalogue, "truncated")) {
                        v("No entries in the scanned portion.")
                      } else {
                        v("No saved revisions found.")
                      },
                    ) +
                    " " +
                    string(
                      if truthy(prop(catalogue, "truncated")) {
                        v(
                          "Library limit reached (40 entries/design directories/revisions per design). More saved work may exist; use exact-ID re-open below.",
                        )
                      } else {
                        v("Read-only library refreshed.")
                      },
                    ),
                  ),
                )
              })
              |> ignore
              @host.checked(() => {
                invoke(message, [
                  v("Library refreshed. Your editable fields were kept."),
                ])
              })
              |> ignore
              fallthrough
            })
            match attempted {
              Ok(value) => if !same(value, fallthrough) { return value }
              Err(thrown) => {
                let error_value = thrown
                if truthy(v(same(token, generation))) {
                  @host.checked(() => {
                    put(
                      invoke(el, [v("library-status")]),
                      "textContent",
                      v(
                        "Library unavailable. Previous comparison cleared; your editable fields were kept.",
                      ),
                    )
                  })
                  |> ignore
                }
                return @host.reject(error_value)
              }
            }
            undef()
          })
        }),
      ])
    }),
  ])
  |> ignore
  let inspect_entry : V = v((entry : V) => {
    promise(() => {
      let view : V = wait(() => {
        invoke(request, [
          v("open"),
          obj([
            ("design_id", prop(entry, "design_id")),
            ("revision", prop(entry, "revision")),
          ]),
        ])
      })
      let group_41264 : V = wait(() => {
        verify_view(view, prop(entry, "design_id"), prop(entry, "revision"))
      })
      let design : V = prop(group_41264, "design")
      if truthy(
          v(
            !same(
              prop(prop(view, "draft"), "design_digest"),
              prop(entry, "design_digest"),
            ),
          ),
        ) {
        return @host.reject(
          make(global_value("Error"), [
            v(
              "Saved draft changed since the library was read. Refresh the library before continuing.",
            ),
          ]),
        )
      }
      return obj([("view", view), ("design", design), ("entry", entry)])
    })
  })
  call(invoke(el, [v("compare")]), "addEventListener", [
    v("click"),
    v(() => {
      invoke(run, [
        v((token : V) => {
          promise(() => {
            let left : V = @host.checked(() => invoke(entry_for, [v("left")]))
            let right : V = @host.checked(() => invoke(entry_for, [v("right")]))
            @host.checked(() => invoke(clear_comparison, [])) |> ignore
            if truthy(fallback(v(!truthy(left)), () => v(!truthy(right)))) {
              return @host.reject(
                make(global_value("Error"), [
                  v("Choose two readable saved revisions first."),
                ]),
              )
            }
            let a : V = wait(() => invoke(inspect_entry, [left]))
            let b : V = if truthy(
                v(
                  same(
                    invoke(library_key, [left]),
                    invoke(library_key, [right]),
                  ),
                ),
              ) {
              a
            } else {
              wait(() => invoke(inspect_entry, [right]))
            }
            if truthy(v(!same(token, generation))) {
              return undef()
            }
            @host.checked(() => {
              inspected = obj([("left", a), ("right", b)])
              inspected
            })
            |> ignore
            @host.checked(() => invoke(fill_reuse_choices, [])) |> ignore
            for
              element_42014 in entries(
                call(global_value("Object"), "entries", [inspected]),
              ) {
              let group_42014 : V = element_42014
              let side : V = opt(group_42014, "0")
              let data : V = opt(group_42014, "1")
              @host.checked(() => {
                put(
                  invoke(el, [v(string(side) + "-summary")]),
                  "textContent",
                  v(
                    string(
                      fallback(
                        prop(prop(prop(data, "design"), "mission"), "name"),
                        () => prop(prop(data, "entry"), "design_id"),
                      ),
                    ) +
                    "\n" +
                    string(invoke(library_key, [prop(data, "entry")])) +
                    " · " +
                    string(prop(prop(data, "view"), "state")) +
                    "\nSaved " +
                    string(
                      prop(prop(prop(data, "view"), "draft"), "recorded_at"),
                    ) +
                    "\n" +
                    string(
                      prop(prop(prop(data, "view"), "draft"), "design_digest"),
                    ) +
                    string(
                      if truthy(
                          v(
                            same(
                              prop(prop(data, "view"), "state"),
                              v("unconfirmed"),
                            ),
                          ),
                        ) {
                        v(
                          "\nPartial or changed build evidence; only the verified draft is comparable.",
                        )
                      } else {
                        v("")
                      },
                    ),
                  ),
                )
              })
              |> ignore
            }
            let rows : V = @host.checked(() => {
              compare_designs(prop(a, "design"), prop(b, "design"))
            })
            for
              element_42455 in entries(
                sequence([
                  sequence([v("Task loop"), v("diff-loop")]),
                  sequence([v("Mechanisms"), v("diff-mechanisms")]),
                  sequence([v("Scenarios"), v("diff-scenarios")]),
                  sequence([v("Speed (m/s)"), v("diff-speed")]),
                ]),
              ) {
              let group_42455 : V = element_42455
              let group : V = opt(group_42455, "0")
              let target : V = opt(group_42455, "1")
              @host.checked(() => {
                put(
                  invoke(el, [target]),
                  "textContent",
                  call(
                    call(
                      call(rows, "filter", [
                        v((row : V) => v(same(prop(row, "group"), group))),
                      ]),
                      "map",
                      [
                        v((row : V) => {
                          v(
                            string(
                              if truthy(prop(row, "changed")) {
                                v("Changed")
                              } else {
                                v("Same")
                              },
                            ) +
                            " · " +
                            string(prop(row, "label")) +
                            "\nA: " +
                            string(prop(row, "left")) +
                            "\nB: " +
                            string(prop(row, "right")),
                          )
                        }),
                      ],
                    ),
                    "join",
                    [v("\n\n")],
                  ),
                )
              })
              |> ignore
            }
            let count : V = @host.checked(() => {
              prop(
                call(rows, "filter", [v((row : V) => prop(row, "changed"))]),
                "length",
              )
            })
            @host.checked(() => {
              put(
                invoke(el, [v("comparison-status")]),
                "textContent",
                v(
                  string(count) +
                  " changed field" +
                  string(
                    if truthy(v(same(count, v(1)))) {
                      v("")
                    } else {
                      v("s")
                    },
                  ) +
                  " across task loop, mechanisms, scenarios and speed." +
                  string(
                    if truthy(v(same(a, b))) {
                      v(" Same saved revision selected twice.")
                    } else {
                      v("")
                    },
                  ) +
                  " This does not evaluate mission performance.",
                ),
              )
            })
            |> ignore
            @host.checked(() => {
              invoke(message, [
                v(
                  "Saved revisions inspected. Reuse selected concept items in your current editor, or fork an entire draft.",
                ),
              ])
            })
            |> ignore
            undef()
          })
        }),
      ])
    }),
  ])
  |> ignore
  call(invoke(el, [v("reuse-preview")]), "addEventListener", [
    v("click"),
    v(() => {
      if truthy(busy) {
        return undef()
      }
      invoke(clear_reuse, []) |> ignore
      let attempted = wrap_exception(() => {
        let source : V = invoke(reuse_source, [])
        if truthy(v(!truthy(source))) {
          return throw_value(
            make(global_value("Error"), [
              v("Inspect a saved concept before selecting items to reuse."),
            ]),
          )
        }
        let values : V = invoke(read_fields, [])
        let selection : V = invoke(reuse_selection, [])
        let combined : V = reuse_design_items(
          parse_design_fields(values),
          prop(source, "design"),
          selection,
        )
        ({
          reuse_preview = obj([
            ("source", source),
            ("values", call(global_value("JSON"), "stringify", [values])),
            ("selection", call(global_value("JSON"), "stringify", [selection])),
            ("combined", combined),
          ])
          reuse_preview
        })
        |> ignore
        put(
          invoke(el, [v("reuse-result")]),
          "textContent",
          call(global_value("JSON"), "stringify", [
            obj([
              ("source", invoke(library_key, [prop(source, "entry")])),
              ("source_digest", prop(prop(source, "entry"), "design_digest")),
              ("selected_items", selection),
              ("combined_design", combined),
            ]),
            absent,
            v(2),
          ]),
        )
        |> ignore
        put(
          invoke(el, [v("reuse-status")]),
          "textContent",
          v(
            "Preview only: add " +
            string(prop(prop(selection, "mechanisms"), "length")) +
            " mechanisms and " +
            string(prop(prop(selection, "scenarios"), "length")) +
            " scenarios to " +
            string(prop(combined, "design_id")) +
            "/" +
            string(prop(combined, "revision")) +
            ". Review all combined fields before Apply. Nothing was saved or built.",
          ),
        )
        |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let error_value = thrown
          put(
            invoke(el, [v("reuse-status")]),
            "textContent",
            v("Reuse unavailable: " + string(prop(error_value, "message"))),
          )
          |> ignore
        }
      }
      invoke(update, []) |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(el, [v("reuse-apply")]), "addEventListener", [
    v("click"),
    v(() => {
      invoke(run, [
        v((token : V) => {
          promise(() => {
            let preview : V = reuse_preview
            if truthy(v(!truthy(preview))) {
              return @host.reject(
                make(global_value("Error"), [
                  v("Preview selected reuse before applying it."),
                ]),
              )
            }
            @host.checked(() => {
              invoke(clear_reuse, [
                v(
                  "Re-reading the digest-bound source before applying selected items…",
                ),
              ])
            })
            |> ignore
            let attempted = wrap_async(() => {
              let fresh : V = wait(() => {
                invoke(inspect_entry, [prop(prop(preview, "source"), "entry")])
              })
              if truthy(v(!same(token, generation))) {
                return undef()
              }
              if truthy(
                  @host.checked(() => {
                    fallback(
                      fallback(
                        v(
                          !same(
                            prop(preview, "source"),
                            invoke(reuse_source, []),
                          ),
                        ),
                        () => {
                          v(
                            !same(
                              prop(preview, "values"),
                              call(global_value("JSON"), "stringify", [
                                invoke(read_fields, []),
                              ]),
                            ),
                          )
                        },
                      ),
                      () => {
                        v(
                          !same(
                            prop(preview, "selection"),
                            call(global_value("JSON"), "stringify", [
                              invoke(reuse_selection, []),
                            ]),
                          ),
                        )
                      },
                    )
                  }),
                ) {
                return @host.reject(
                  make(global_value("Error"), [
                    v(
                      "Source selection or editable fields changed. Preview selected reuse again.",
                    ),
                  ]),
                )
              }
              let combined : V = @host.checked(() => {
                reuse_design_items(
                  parse_design_fields(invoke(read_fields, [])),
                  prop(fresh, "design"),
                  call(global_value("JSON"), "parse", [
                    prop(preview, "selection"),
                  ]),
                )
              })
              if truthy(
                  @host.checked(() => {
                    v(
                      !same(
                        call(global_value("JSON"), "stringify", [combined]),
                        call(global_value("JSON"), "stringify", [
                          prop(preview, "combined"),
                        ]),
                      ),
                    )
                  }),
                ) {
                return @host.reject(
                  make(global_value("Error"), [
                    v(
                      "Combined concept changed since preview. Inspect and preview again.",
                    ),
                  ]),
                )
              }
              @host.checked(() => invoke(show_editable_copy, [combined]))
              |> ignore
              @host.checked(() => {
                put(
                  invoke(el, [v("reuse-status")]),
                  "textContent",
                  v(
                    "Applied selected declarations from " +
                    string(invoke(library_key, [prop(fresh, "entry")])) +
                    " (" +
                    string(prop(prop(fresh, "entry"), "design_digest")) +
                    ") to editable " +
                    string(prop(combined, "design_id")) +
                    "/" +
                    string(prop(combined, "revision")) +
                    ". Review and save a new revision; no build or hardware action occurred.",
                  ),
                )
              })
              |> ignore
              @host.checked(() => {
                invoke(message, [
                  v(
                    "Selected concept items added to the current editor. Nothing was saved or built.",
                  ),
                ])
              })
              |> ignore
              fallthrough
            })
            match attempted {
              Ok(value) => if !same(value, fallthrough) { return value }
              Err(thrown) => {
                let error_value = thrown
                if truthy(v(same(token, generation))) {
                  @host.checked(() => {
                    invoke(clear_reuse, [
                      v(
                        "Reuse not applied: " +
                        string(prop(error_value, "message")) +
                        " Preview again after inspecting the source.",
                      ),
                    ])
                  })
                  |> ignore
                }
                return @host.reject(error_value)
              }
            }
            undef()
          })
        }),
      ])
    }),
  ])
  |> ignore
  call(invoke(el, [v("fork")]), "addEventListener", [
    v("click"),
    v(() => {
      invoke(run, [
        v((token : V) => {
          promise(() => {
            let source : V = @host.checked(() => {
              optional_lookup(
                inspected,
                fallback(prop(invoke(el, [v("fork-source")]), "value"), () => {
                  v("left")
                }),
              )
            })
            if truthy(v(!truthy(source))) {
              return @host.reject(
                make(global_value("Error"), [
                  v("Inspect saved revisions before forking."),
                ]),
              )
            }
            let revision : V = @host.checked(() => {
              call(prop(invoke(el, [v("fork-revision")]), "value"), "trim", [])
            })
            if truthy(
                @host.checked(() => {
                  fallback(v(!truthy(call(k_slug.val, "test", [revision]))), () => {
                    v(same(revision, prop(prop(source, "entry"), "revision")))
                  })
                }),
              ) {
              return @host.reject(
                make(global_value("Error"), [
                  v(
                    "Choose a new lowercase revision name (1–64 characters), different from the source.",
                  ),
                ]),
              )
            }
            if truthy(
                @host.checked(() => {
                  call(entries_value, "some", [
                    v((entry : V) => {
                      then_value(
                        v(
                          same(
                            prop(entry, "design_id"),
                            prop(prop(source, "entry"), "design_id"),
                          ),
                        ),
                        () => v(same(prop(entry, "revision"), revision)),
                      )
                    }),
                  ])
                }),
              ) {
              return @host.reject(
                make(global_value("Error"), [
                  v(
                    "That revision already exists in the library. Choose a new name.",
                  ),
                ]),
              )
            }
            if truthy(
                {
                  let condition = invoke(has_edits, [])
                  if truthy(condition) {
                    v(!truthy(wait(() => invoke(permit_replace, []))))
                  } else {
                    condition
                  }
                },
              ) {
              return undef()
            }
            let fresh : V = wait(() => {
              invoke(inspect_entry, [prop(source, "entry")])
            })
            if truthy(v(!same(token, generation))) {
              return undef()
            }
            @host.checked(() => {
              invoke(show_editable_copy, [
                merge([
                  obj([]),
                  prop(fresh, "design"),
                  obj([("revision", revision)]),
                ]),
              ])
            })
            |> ignore
            @host.checked(() => {
              invoke(message, [
                v(
                  "Forked " +
                  string(invoke(library_key, [prop(source, "entry")])) +
                  " into editable " +
                  string(prop(prop(source, "entry"), "design_id")) +
                  "/" +
                  string(revision) +
                  ". Review and explicitly save; nothing was written or built.",
                ),
              ])
            })
            |> ignore
            undef()
          })
        }),
      ])
    }),
  ])
  |> ignore
  call(invoke(el, [v("template")]), "addEventListener", [
    v("click"),
    v(() => {
      promise(() => {
        if truthy(
            {
              let condition = busy
              if truthy(condition) {
                condition
              } else {
                let condition = invoke(has_edits, [])
                if truthy(condition) {
                  v(!truthy(wait(() => invoke(permit_replace, []))))
                } else {
                  condition
                }
              }
            },
          ) {
          return undef()
        }
        ({
          generation = combine(generation, v(1))
          generation
        })
        |> ignore
        @host.checked(() => invoke(populate, [excavation_draft()])) |> ignore
        @host.checked(() => invoke(invalidate, [])) |> ignore
        @host.checked(() => {
          invoke(message, [
            v(
              "Edit this starting concept, give it a design ID and save a revision.",
            ),
          ])
        })
        |> ignore
        @host.checked(() => invoke(update, [])) |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  call(invoke(el, [v("open")]), "addEventListener", [
    v("click"),
    v(() => {
      invoke(run, [
        v((token : V) => {
          promise(() => {
            if truthy(
                {
                  let condition = invoke(has_edits, [])
                  if truthy(condition) {
                    v(!truthy(wait(() => invoke(permit_replace, []))))
                  } else {
                    condition
                  }
                },
              ) {
              return undef()
            }
            let group_47260 : V = @host.checked(() => invoke(selected, []))
            let id : V = prop(group_47260, "id")
            let revision : V = prop(group_47260, "revision")
            @host.checked(() => invoke(invalidate, [])) |> ignore
            let view : V = wait(() => {
              invoke(request, [
                v("open"),
                obj([("design_id", id), ("revision", revision)]),
              ])
            })
            if truthy(
                then_value(
                  wait(() => invoke(display, [view, id, revision, token])),
                  () => v(!same(prop(view, "state"), v("unconfirmed"))),
                ),
              ) {
              @host.checked(() => {
                invoke(message, [
                  v(
                    "Saved revision re-opened. Change the revision name before saving edits.",
                  ),
                ])
              })
              |> ignore
            }
            undef()
          })
        }),
      ])
    }),
  ])
  |> ignore
  call(invoke(el, [v("save")]), "addEventListener", [
    v("click"),
    v(() => {
      invoke(run, [
        v((token : V) => {
          promise(() => {
            if truthy(
                @host.checked(() => call(uncertain, "has", [invoke(key, [])])),
              ) {
              return @host.reject(
                make(global_value("Error"), [
                  v(
                    "Re-open this revision before repeating an unconfirmed save.",
                  ),
                ]),
              )
            }
            let design : V = @host.checked(() => {
              parse_design_fields(
                call(global_value("Object"), "fromEntries", [
                  call(field_ids, "map", [
                    v((id : V) => {
                      sequence([
                        id,
                        call(prop(lookup(fields, id), "value"), "trim", []),
                      ])
                    }),
                  ]),
                ]),
              )
            })
            let identity : V = v(
              string(prop(design, "design_id")) +
              "/" +
              string(prop(design, "revision")),
            )
            let attempted = wrap_async(() => {
              let view : V = wait(() => {
                invoke(request, [
                  v("save"),
                  obj([("design", design), ("recorded_at", invoke(now, []))]),
                ])
              })
              if truthy(
                  then_value(
                    wait(() => {
                      invoke(display, [
                        view,
                        prop(design, "design_id"),
                        prop(design, "revision"),
                        token,
                      ])
                    }),
                    () => v(!same(prop(view, "state"), v("unconfirmed"))),
                  ),
                ) {
                @host.checked(() => {
                  invoke(message, [
                    v(
                      "Draft saved. Build it when the loop, mechanisms and validation scenarios look right.",
                    ),
                  ])
                })
                |> ignore
              }
              fallthrough
            })
            match attempted {
              Ok(value) => if !same(value, fallthrough) { return value }
              Err(thrown) => {
                let error_value = thrown
                @host.checked(() => call(uncertain, "add", [identity]))
                |> ignore
                if truthy(v(same(token, generation))) {
                  @host.checked(() => invoke(invalidate, [])) |> ignore
                }
                return @host.reject(
                  make(global_value("Error"), [
                    v(
                      string(prop(error_value, "message")) +
                      " Re-open to check the outcome. Your fields were kept; no retry was made.",
                    ),
                  ]),
                )
              }
            }
            undef()
          })
        }),
        v(true),
      ])
    }),
  ])
  |> ignore
  call(invoke(el, [v("build")]), "addEventListener", [
    v("click"),
    v(() => {
      invoke(run, [
        v((token : V) => {
          promise(() => {
            if truthy(
                @host.checked(() => {
                  fallback(v(!truthy(invoke(current, []))), () => {
                    v(!same(prop(saved, "state"), v("draft")))
                  })
                }),
              ) {
              return @host.reject(
                make(global_value("Error"), [
                  v("Save or re-open the exact draft before building."),
                ]),
              )
            }
            let draft : V = prop(saved, "draft")
            let identity : V = @host.checked(() => invoke(key, []))
            let attempted = wrap_async(() => {
              let view : V = wait(() => {
                invoke(request, [
                  v("build"),
                  obj([
                    ("design_id", prop(draft, "design_id")),
                    ("revision", prop(draft, "revision")),
                    ("expected_digest", prop(draft, "design_digest")),
                  ]),
                ])
              })
              if truthy(
                  then_value(
                    wait(() => {
                      invoke(display, [
                        view,
                        prop(draft, "design_id"),
                        prop(draft, "revision"),
                        token,
                      ])
                    }),
                    () => v(same(prop(view, "state"), v("built"))),
                  ),
                ) {
                @host.checked(() => {
                  invoke(message, [
                    v(
                      "Fresh digital revision built and artifact-validated. Your previous robot revisions are unchanged.",
                    ),
                  ])
                })
                |> ignore
              }
              fallthrough
            })
            match attempted {
              Ok(value) => if !same(value, fallthrough) { return value }
              Err(thrown) => {
                let error_value = thrown
                @host.checked(() => call(uncertain, "add", [identity]))
                |> ignore
                if truthy(v(same(token, generation))) {
                  @host.checked(() => invoke(invalidate, [])) |> ignore
                }
                return @host.reject(
                  make(global_value("Error"), [
                    v(
                      string(prop(error_value, "message")) +
                      " Build outcome unconfirmed. Re-open this revision; no automatic retry was made.",
                    ),
                  ]),
                )
              }
            }
            undef()
          })
        }),
        v(true),
      ])
    }),
  ])
  |> ignore
  call(invoke(el, [v("export")]), "addEventListener", [
    v("click"),
    v(() => {
      invoke(run, [
        v((token : V) => {
          promise(() => {
            if truthy(
                @host.checked(() => {
                  fallback(v(!truthy(invoke(current, []))), () => {
                    v(!same(prop(saved, "state"), v("built")))
                  })
                }),
              ) {
              return @host.reject(
                make(global_value("Error"), [
                  v("Re-open the exact built revision before exporting."),
                ]),
              )
            }
            let draft : V = prop(saved, "draft")
            let selected_package_digest : V = prop(
              prop(saved, "package"),
              "package_digest",
            )
            let envelope : V = wait(() => {
              invoke(request, [
                v("export"),
                obj([
                  ("design_id", prop(draft, "design_id")),
                  ("revision", prop(draft, "revision")),
                  ("expected_digest", prop(draft, "design_digest")),
                ]),
              ])
            })
            wait(() => {
              inspect_simulation_input(
                envelope,
                prop(draft, "design_id"),
                prop(draft, "revision"),
              )
            })
            |> ignore
            if truthy(
                v(
                  !same(
                    prop(envelope, "package_digest"),
                    selected_package_digest,
                  ),
                ),
              ) {
              return @host.reject(
                make(global_value("Error"), [
                  v(
                    "The built package changed after selection. Re-open before exporting.",
                  ),
                ]),
              )
            }
            if truthy(v(!same(token, generation))) {
              return undef()
            }
            @host.checked(() => {
              invoke(download, [
                envelope,
                prop(draft, "design_id"),
                prop(draft, "revision"),
              ])
            })
            |> ignore
            @host.checked(() => {
              put(
                invoke(el, [v("export-status")]),
                "textContent",
                v(
                  "Simulation-input package downloaded with exact source bindings. Import it in MoonMoon and add mission/site evidence; no simulation was run.",
                ),
              )
            })
            |> ignore
            @host.checked(() => {
              invoke(message, [
                v("Download ready. This package is digital robot input only."),
              ])
            })
            |> ignore
            undef()
          })
        }),
      ])
    }),
  ])
  |> ignore
  ({
    rehearsal = invoke(
      prop(prop(api_bindings, "dependency_1"), "mountMissionRehearsal"),
      [
        obj([
          ("root", root),
          ("dialog", dialog),
          ("blocked", v(() => { return busy })),
          (
            "readDesign",
            v(() => {
              parse_design_fields(
                call(global_value("Object"), "fromEntries", [
                  call(field_ids, "map", [
                    v((id : V) => {
                      sequence([
                        id,
                        call(prop(lookup(fields, id), "value"), "trim", []),
                      ])
                    }),
                  ]),
                ]),
              )
            }),
          ),
        ]),
      ],
    )
    rehearsal
  })
  |> ignore
  invoke(update, []) |> ignore
  return obj([("whenIdle", v(() => { return last_task }))])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  k_api.val = v("/api/moonrobo/design-workbench/")
  k_slug.val = make(global_value("RegExp"), [v("^[a-z0-9_-]{1,64}$"), v("")])
  k_portable_bytes.val = v(2.0 * 1024.0 * 1024.0)
  k_panel.val = v(
    "\n  <header class=\"digital-trials-heading\"><div><h2 id=\"design-workbench-title\">Build a robot concept</h2></div><button id=\"dw-close\" class=\"dialog-close\" type=\"button\" aria-label=\"Close\"><span class=\"close-mark\" aria-hidden=\"true\">×</span></button></header>\n  <p class=\"digital-trials-boundary\">Excavation-haul rover · simulation only</p>\n  <p id=\"dw-status\" role=\"status\" aria-live=\"polite\">Start a draft, or browse your saved design library.</p>\n  <div data-tool-workspace>\n  " +
    string(
      invoke(prop(prop(api_bindings, "dependency_2"), "toolTabs"), [
        v("dw"),
        sequence([
          sequence([v("design"), v("Design"), v("design")]),
          sequence([v("library"), v("Library"), v("data")]),
          sequence([v("import"), v("Import"), v("robot")]),
          sequence([v("rehearse"), v("Rehearse"), v("operate")]),
        ]),
      ]),
    ) +
    "\n  <section id=\"dw-panel-import\" role=\"tabpanel\" aria-labelledby=\"dw-tab-import\" tabindex=\"0\" hidden>\n    <h3 id=\"dw-portable-title\">Bring a concept from another workspace</h3>\n    <label for=\"dw-portable-file\">Exported simulation-input envelope (JSON, up to 2 MiB)</label><input id=\"dw-portable-file\" type=\"file\" accept=\".json,application/json\" />\n    <button id=\"dw-portable-inspect\" type=\"button\">Inspect local concept file</button>\n    <p id=\"dw-portable-status\" role=\"status\" aria-live=\"polite\">Choose a local MoonRobo simulation-input envelope. Inspection leaves your editor unchanged.</p>\n    <pre id=\"dw-portable-source\" tabindex=\"0\" aria-label=\"Portable concept source identity and editable fields\"></pre>\n    <div class=\"design-workbench-grid\"><div><label for=\"dw-portable-id\">New local design ID</label><input id=\"dw-portable-id\" autocomplete=\"off\" placeholder=\"my-local-rover\" /></div><div><label for=\"dw-portable-revision\">New local revision</label><input id=\"dw-portable-revision\" autocomplete=\"off\" placeholder=\"r1\" /></div></div>\n    <button id=\"dw-portable-preview\" type=\"button\">Preview local concept replacement</button>\n    <pre id=\"dw-portable-result\" tabindex=\"0\" aria-label=\"All replacement concept fields\"></pre>\n    <button id=\"dw-portable-apply\" type=\"button\">Replace editor with previewed concept</button>\n    <details><summary>Import details</summary><p>Choose a new local ID and revision. Review all fields before replacing the editor. Importing a concept does not establish hardware readiness; save and build it separately.</p></details>\n  </section>\n  <section id=\"dw-panel-library\" class=\"design-library\" role=\"tabpanel\" aria-labelledby=\"dw-tab-library\" tabindex=\"0\" hidden>\n    <h3 id=\"dw-library-title\">Saved design library</h3>\n    <button id=\"dw-catalogue\" type=\"button\">Refresh saved designs</button>\n    <p id=\"dw-library-status\" role=\"status\">Refresh to discover saved revisions. Browsing and comparing are read-only.</p>\n    <pre id=\"dw-library-issues\" aria-label=\"Saved revision warnings\"></pre>\n    <div class=\"design-workbench-grid\">\n      <div><label for=\"dw-left\">Revision A</label><select id=\"dw-left\"><option value=\"\">Choose a saved revision</option></select><pre id=\"dw-left-summary\">No revision inspected</pre></div>\n      <div><label for=\"dw-right\">Revision B</label><select id=\"dw-right\"><option value=\"\">Choose a saved revision</option></select><pre id=\"dw-right-summary\">No revision inspected</pre></div>\n    </div>\n    <button id=\"dw-compare\" type=\"button\">Inspect and compare selected revisions</button>\n    <p id=\"dw-comparison-status\" role=\"status\">Choose two revisions. Comparing a revision with itself is allowed.</p>\n    <div class=\"design-workbench-grid\">\n      <div><h4>Task loop</h4><pre id=\"dw-diff-loop\"></pre><h4>Mechanisms</h4><pre id=\"dw-diff-mechanisms\"></pre></div>\n      <div><h4>Validation scenarios</h4><pre id=\"dw-diff-scenarios\"></pre><h4>Speed limits (m/s)</h4><pre id=\"dw-diff-speed\"></pre></div>\n    </div>\n    <details><summary>Reuse selected concept items</summary>\n    <label for=\"dw-reuse-source\">Inspected source</label><select id=\"dw-reuse-source\"><option value=\"left\">Revision A</option><option value=\"right\">Revision B</option></select>\n    <label for=\"dw-reuse-group\">Source groups</label><select id=\"dw-reuse-group\"><option value=\"both\">Mechanisms and scenarios</option><option value=\"mechanisms\">Mechanisms only</option><option value=\"scenarios\">Scenarios only</option></select>\n    <div class=\"design-workbench-grid\"><div><label for=\"dw-reuse-mechanisms\">Mechanisms to add (Ctrl/Command for several)</label><select id=\"dw-reuse-mechanisms\" multiple size=\"4\"></select></div><div><label for=\"dw-reuse-scenarios\">Scenarios to add (Ctrl/Command for several)</label><select id=\"dw-reuse-scenarios\" multiple size=\"4\"></select></div></div>\n    <button id=\"dw-reuse-preview\" type=\"button\">Preview selected reuse</button><button id=\"dw-reuse-apply\" type=\"button\">Apply preview to editable fields</button>\n    <p id=\"dw-reuse-status\" role=\"status\" aria-live=\"polite\">Inspect a saved concept, select source items and preview them with your current editable design.</p>\n    <pre id=\"dw-reuse-result\" tabindex=\"0\" aria-label=\"Combined concept fields preview\"></pre>\n    <p>Only selected declarations are added. Existing ID conflicts and totals above 12 mechanisms or 12 scenarios are rejected. Apply re-reads the exact source digest and fills the editor; save and build remain separate. Use a new revision before saving changes to a saved design. No hardware readiness or execution authority is copied.</p>\n    </details>\n    <details><summary>Fork revision</summary>\n    <label for=\"dw-fork-source\">Fork inspected revision</label><select id=\"dw-fork-source\"><option value=\"left\">Revision A</option><option value=\"right\">Revision B</option></select>\n    <label for=\"dw-fork-revision\">New revision name</label><input id=\"dw-fork-revision\" autocomplete=\"off\" placeholder=\"r2\" />\n    <button id=\"dw-fork\" type=\"button\">Fork into editable fields</button>\n    <p>Forking opens a copy in Design. Save the new revision separately.</p>\n    </details>\n  </section>\n  <div id=\"dw-panel-design\" class=\"design-workbench-grid\" role=\"tabpanel\" aria-labelledby=\"dw-tab-design\" tabindex=\"0\">\n    <section><h3>1. Describe the digital robot</h3><button id=\"dw-template\" type=\"button\">Start excavation-haul draft</button>\n      <label for=\"dw-id\">Design ID</label><input id=\"dw-id\" autocomplete=\"off\" placeholder=\"south-site-hauler\" />\n      <label for=\"dw-revision\">Revision</label><input id=\"dw-revision\" autocomplete=\"off\" placeholder=\"r1\" />\n      <label for=\"dw-name\">Display name</label><input id=\"dw-name\" />\n      <button id=\"dw-open\" type=\"button\">Re-open saved revision</button>\n      <label for=\"dw-steps\">Task loop · 4–24 steps, one per line</label><textarea id=\"dw-steps\" rows=\"5\"></textarea>\n      <label for=\"dw-mechanisms\">Mechanisms · 3–12 lines: ID | kind</label><textarea id=\"dw-mechanisms\" rows=\"4\" spellcheck=\"false\"></textarea>\n      <label for=\"dw-scenarios\">Validation scenarios · 3–12 lines: ID | expected outcome</label><textarea id=\"dw-scenarios\" rows=\"5\"></textarea>\n      <div class=\"design-speed\"><div><label for=\"dw-min\">Minimum speed (m/s)</label><input id=\"dw-min\" type=\"number\" min=\"0.001\" max=\"0.5\" step=\"0.001\" /></div><div><label for=\"dw-max\">Maximum speed (m/s)</label><input id=\"dw-max\" type=\"number\" min=\"0.001\" max=\"0.5\" step=\"0.001\" /></div></div>\n      <p>Changes need a new revision. Saved drafts and builds are immutable; earlier revisions stay available.</p>\n      <button id=\"dw-save\" type=\"button\">Save draft revision</button>\n    </section>\n    <section><h3>2. Build and inspect</h3><p id=\"dw-state\">No saved revision selected</p><button id=\"dw-build\" type=\"button\">Build this digital revision</button>\n      <p class=\"digital-trials-warning\">Concept preview only. Validate dynamics and mission outcomes in simulation.</p>\n      <details><summary>Build details</summary><pre id=\"dw-preview\" tabindex=\"0\" aria-label=\"Saved design and generated artifact summary\">No build yet.</pre></details>\n      <h3>3. Continue in MoonMoon</h3><button id=\"dw-export\" type=\"button\">Download simulation-input package</button>\n      <p id=\"dw-export-status\">Build a saved revision first. MoonMoon still needs site, terrain, mission criteria and calibration evidence before simulation.</p>\n    </section>\n  </div>\n  <div id=\"dw-panel-rehearse\" role=\"tabpanel\" aria-labelledby=\"dw-tab-rehearse\" tabindex=\"0\" hidden>" +
    string(prop(prop(api_bindings, "dependency_1"), "REHEARSAL_PANEL")) +
    "</div>\n  </div>",
  )
  obj([
    ("compareDesigns", v(compare_designs)),
    ("reuseDesignItems", v(reuse_design_items)),
    ("excavationDraft", v(excavation_draft)),
    ("parseDesignFields", v(parse_design_fields)),
    ("inspectSimulationInput", v(inspect_simulation_input)),
    ("inspectPortableConcept", v(inspect_portable_concept)),
    ("downloadSimulationInput", v(download_simulation_input)),
    ("mountDesignWorkbench", v(mount_design_workbench)),
  ])
}
