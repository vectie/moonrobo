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
  lookup,
  truthy,
  number,
  same,
  combine,
  obj,
  accessor,
  sequence,
  entries,
  spread,
  fallback,
  then_value,
  default_value,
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
let conditions : Ref[V] = Ref(undef())

///|
let attempt_fields : Ref[V] = Ref(undef())

///|
let sources : Ref[V] = Ref(undef())

///|
let keys : Ref[V] = Ref(undef())

///|
let conflict : Ref[V] = Ref(undef())

///|
let plan_conflict : Ref[V] = Ref(undef())

///|
let read_failed : Ref[V] = Ref(undef())

///|
let named : Ref[V] = Ref(undef())

///|
let matches : Ref[V] = Ref(undef())

///|
fn valid(row : V) -> V {
  return then_value(
    then_value(
      then_value(
        then_value(
          then_value(
            then_value(
              then_value(
                then_value(
                  then_value(row, () => {
                    call(attempt_fields.val, "every", [
                      v((key : V) => invoke(named.val, [lookup(row, key)])),
                    ])
                  }),
                  () => call(sources.val, "includes", [prop(row, "source")]),
                ),
                () => {
                  call(
                    sequence([
                      v(""),
                      v("pick"),
                      v("carry"),
                      v("place"),
                      v("stop"),
                      v("unstarted"),
                    ]),
                    "includes",
                    [prop(row, "failure_stage")],
                  )
                },
              ),
              () => {
                v(
                  same(
                    prop(row, "completed"),
                    v(!truthy(prop(row, "failure_stage"))),
                  ),
                )
              },
            ),
            () => {
              call(global_value("Number"), "isFinite", [prop(row, "minutes")])
            },
          ),
          () => v(number(prop(row, "minutes")) >= 0.0),
        ),
        () => {
          call(global_value("Number"), "isInteger", [prop(row, "interventions")])
        },
      ),
      () => v(number(prop(row, "interventions")) >= 0.0),
    ),
    () => v(number(prop(row, "interventions")) <= 2147483647.0),
  )
}

///|
fn assignments(plans : V) -> V {
  let names : V = make(global_value("Set"), [])
  let refs : V = make(global_value("Map"), [])
  for plan in entries(plans) {
    if truthy(
        fallback(
          fallback(
            fallback(
              fallback(
                fallback(v(!truthy(plan)), () => {
                  v(!truthy(invoke(named.val, [prop(plan, "name")])))
                }),
                () => call(names, "has", [prop(plan, "name")]),
              ),
              () => {
                v(
                  !truthy(
                    call(conditions.val, "every", [
                      v((k : V) => invoke(named.val, [lookup(plan, k)])),
                    ]),
                  ),
                )
              },
            ),
            () => {
              v(
                !truthy(
                  call(global_value("Array"), "isArray", [
                    prop(plan, "attempts"),
                  ]),
                ),
              )
            },
          ),
          () => v(!truthy(prop(prop(plan, "attempts"), "length"))),
        ),
      ) {
      return throw_value(make(global_value("Error"), [v("Invalid plan")]))
    }
    call(names, "add", [prop(plan, "name")]) |> ignore
    for attempt in entries(prop(plan, "attempts")) {
      if truthy(
          fallback(
            fallback(
              v(!truthy(invoke(named.val, [opt(attempt, "reference")]))),
              () => call(refs, "has", [prop(attempt, "reference")]),
            ),
            () => {
              v(
                !truthy(
                  call(sources.val, "includes", [prop(attempt, "source")]),
                ),
              )
            },
          ),
        ) {
        return throw_value(
          make(global_value("Error"), [v("Invalid reference")]),
        )
      }
      let group_1910 : V = plan
      let name : V = prop(group_1910, "name")
      let object_value : V = prop(group_1910, "object")
      let route : V = prop(group_1910, "route")
      let finish : V = prop(group_1910, "finish")
      call(refs, "set", [
        prop(attempt, "reference"),
        obj([
          ("name", name),
          ("object", object_value),
          ("route", route),
          ("finish", finish),
          ("source", prop(attempt, "source")),
        ]),
      ])
      |> ignore
    }
  }
  return refs
}

///|
fn same_plan(a : V, b : V) -> V {
  return then_value(
    then_value(invoke(matches.val, [a, b, conditions.val]), () => {
      v(
        same(
          prop(prop(a, "attempts"), "length"),
          prop(prop(b, "attempts"), "length"),
        ),
      )
    }),
    () => {
      call(prop(a, "attempts"), "every", [
        v((entry : V, i : V) => {
          invoke(matches.val, [
            entry,
            lookup(prop(b, "attempts"), i),
            sequence([v("reference"), v("source")]),
          ])
        }),
      ])
    },
  )
}

///|
fn attempt_book(host_url : V, fetch_impl : V) -> V {
  let url : V = combine(host_url, v("/api/moonrobo/job-observations"))
  let mut saved : V = sequence([])
  let mut drafts : V = sequence([])
  let mut busy : V = v(false)
  let mut status : V = v("")
  let mut unreadable : V = v(false)
  let mut plans : V = sequence([])
  let mut plan_draft : V = absent
  let mut refs : V = make(global_value("Map"), [])
  let rows : V = v(() => {
    sequence(
      spread([
        v(call(global_value("Array"), "from", [saved])),
        v(call(global_value("Array"), "from", [drafts])),
      ]).cast(),
    )
  })
  fn message() -> V {
    if truthy(status) {
      return status
    }
    if truthy(plan_draft) {
      return v("Unsaved plan. Save or undo before recording attempts.")
    }
    if truthy(prop(drafts, "length")) {
      return v(
        "Unsaved attempts. Save to the RoboBook or export a handoff before reloading.",
      )
    }
    if truthy(unreadable) {
      return read_failed.val
    }
    return if truthy(
        fallback(prop(saved, "length"), () => prop(plans, "length")),
      ) {
      v("Saved attempts loaded.")
    } else {
      v("No saved attempts in this RoboBook.")
    }
  }
  fn sync(arg_0 : V) -> V {
    promise(() => {
      let write : V = default_value(arg_0, () => v(false))
      if truthy(
          fallback(busy, () => {
            then_value(
              then_value(write, () => v(!truthy(prop(drafts, "length")))),
              () => v(!truthy(plan_draft)),
            )
          }),
        ) {
        return undef()
      }
      @host.checked(() => {
        busy = v(true)
        busy
      })
      |> ignore
      @host.checked(() => {
        status = if truthy(write) {
          v("Saving attempts…")
        } else {
          v("Reading saved attempts…")
        }
        status
      })
      |> ignore
      {
        defer @host.checked(() => {
            busy = v(false)
            busy
          })
          |> ignore
        let attempted = wrap_async(() => {
          let response : V = wait(() => {
            invoke(fetch_impl, [
              url,
              if truthy(write) {
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [
                      obj([
                        ("observations", drafts),
                        (
                          "plans",
                          if truthy(plan_draft) {
                            sequence([plan_draft])
                          } else {
                            undef()
                          },
                        ),
                      ]),
                    ]),
                  ),
                ])
              } else {
                obj([("method", v("GET")), ("cache", v("no-store"))])
              },
            ])
          })
          if truthy(
              {
                let condition = v(same(prop(response, "status"), v(409)))
                if truthy(condition) {
                  v(
                    same(
                      prop(wait(() => call(response, "json", [])), "code"),
                      v("observation-conflict"),
                    ),
                  )
                } else {
                  condition
                }
              },
            ) {
            @host.checked(() => {
              status = if truthy(plan_draft) {
                plan_conflict.val
              } else {
                conflict.val
              }
              status
            })
            |> ignore
            return undef()
          }
          if truthy(v(!truthy(prop(response, "ok")))) {
            return @host.reject(make(global_value("Error"), []))
          }
          let group_3639 : V = wait(() => call(response, "json", []))
          let observations : V = prop(group_3639, "observations")
          let received_plans : V = default_value(prop(group_3639, "plans"), () => {
            sequence([])
          })
          if truthy(
              @host.checked(() => {
                fallback(
                  fallback(
                    v(
                      !truthy(
                        call(global_value("Array"), "isArray", [observations]),
                      ),
                    ),
                    () => v(!truthy(call(observations, "every", [v(valid)]))),
                  ),
                  () => {
                    v(
                      !truthy(
                        call(global_value("Array"), "isArray", [received_plans]),
                      ),
                    )
                  },
                )
              }),
            ) {
            return @host.reject(make(global_value("Error"), []))
          }
          let assigned : V = @host.checked(() => assignments(received_plans))
          let by_ref : V = @host.checked(() => {
            make(global_value("Map"), [
              call(observations, "map", [
                v((row : V) => sequence([prop(row, "reference"), row])),
              ]),
            ])
          })
          if truthy(
              v(!same(prop(by_ref, "size"), prop(observations, "length"))),
            ) {
            return @host.reject(make(global_value("Error"), []))
          }
          let loaded_plans : V = @host.checked(() => {
            make(global_value("Map"), [
              call(received_plans, "map", [
                v((plan : V) => sequence([prop(plan, "name"), plan])),
              ]),
            ])
          })
          if truthy(
              @host.checked(() => {
                v(
                  !truthy(
                    call(plans, "every", [
                      v((plan : V) => {
                        then_value(
                          call(loaded_plans, "has", [prop(plan, "name")]),
                          () => {
                            same_plan(
                              plan,
                              call(loaded_plans, "get", [prop(plan, "name")]),
                            )
                          },
                        )
                      }),
                    ]),
                  ),
                )
              }),
            ) {
            return @host.reject(make(global_value("Error"), []))
          }
          let aligned : V = v((row : V) => {
            fallback(
              v(!truthy(call(assigned, "has", [prop(row, "reference")]))),
              () => {
                invoke(matches.val, [
                  row,
                  call(assigned, "get", [prop(row, "reference")]),
                  sequence(
                    spread([
                      v(call(global_value("Array"), "from", [conditions.val])),
                      sequence([v("source")]),
                    ]).cast(),
                  ),
                ])
              },
            )
          })
          if truthy(
              @host.checked(() => {
                v(!truthy(call(observations, "every", [aligned])))
              }),
            ) {
            return @host.reject(make(global_value("Error"), []))
          }
          let acknowledged : V = @host.checked(() => {
            then_value(plan_draft, () => {
              call(loaded_plans, "get", [prop(plan_draft, "name")])
            })
          })
          if truthy(plan_draft) {
            if truthy(
                @host.checked(() => {
                  if truthy(acknowledged) {
                    v(!truthy(same_plan(plan_draft, acknowledged)))
                  } else {
                    call(prop(plan_draft, "attempts"), "some", [
                      v((a : V) => {
                        fallback(
                          call(assigned, "has", [prop(a, "reference")]),
                          () => call(by_ref, "has", [prop(a, "reference")]),
                        )
                      }),
                    ])
                  }
                }),
              ) {
              @host.checked(() => {
                status = plan_conflict.val
                status
              })
              |> ignore
              return undef()
            }
            if truthy(then_value(write, () => v(!truthy(acknowledged)))) {
              return @host.reject(make(global_value("Error"), []))
            }
          }
          for draft in entries(drafts) {
            let received : V = @host.checked(() => {
              call(by_ref, "get", [prop(draft, "reference")])
            })
            if truthy(
                @host.checked(() => {
                  fallback(
                    fallback(
                      v(
                        !same(
                          call(refs, "has", [prop(draft, "reference")]),
                          call(assigned, "has", [prop(draft, "reference")]),
                        ),
                      ),
                      () => v(!truthy(invoke(aligned, [draft]))),
                    ),
                    () => {
                      then_value(received, () => {
                        v(
                          !truthy(
                            invoke(matches.val, [draft, received, keys.val]),
                          ),
                        )
                      })
                    },
                  )
                }),
              ) {
              @host.checked(() => {
                status = conflict.val
                status
              })
              |> ignore
              return undef()
            }
            if truthy(then_value(write, () => v(!truthy(received)))) {
              return @host.reject(make(global_value("Error"), []))
            }
          }
          @host.checked(() => {
            saved = observations
            saved
          })
          |> ignore
          @host.checked(() => {
            plans = received_plans
            plans
          })
          |> ignore
          @host.checked(() => {
            refs = assigned
            refs
          })
          |> ignore
          if truthy(acknowledged) {
            @host.checked(() => {
              plan_draft = absent
              plan_draft
            })
            |> ignore
          }
          @host.checked(() => {
            drafts = call(drafts, "filter", [
              v((row : V) => {
                v(!truthy(call(by_ref, "has", [prop(row, "reference")])))
              }),
            ])
            drafts
          })
          |> ignore
          @host.checked(() => {
            unreadable = v(false)
            unreadable
          })
          |> ignore
          @host.checked(() => {
            status = if truthy(v(!truthy(write))) {
              v("")
            } else if truthy(acknowledged) {
              v("Plan saved to this RoboBook.")
            } else {
              v("Attempts saved to this RoboBook.")
            }
            status
          })
          |> ignore
          return v(true)
        })
        match attempted {
          Ok(value) => return value
          Err(thrown) => {
            ignore(thrown)
            if truthy(v(!truthy(write))) {
              @host.checked(() => {
                unreadable = v(true)
                unreadable
              })
              |> ignore
            }
            @host.checked(() => {
              status = if truthy(write) {
                v("Save failed. Retry or export the handoff.")
              } else {
                read_failed.val
              }
              status
            })
            |> ignore
          }
        }
      }
      undef()
    })
  }
  return accessor(
    accessor(
      accessor(
        accessor(
          accessor(
            accessor(
              obj([
                ("rows", rows),
                ("message", v(message)),
                ("sync", v(sync)),
                (
                  "plan",
                  v((plan : V) => {
                    if truthy(fallback(busy, () => plan_draft)) {
                      return v(false)
                    }
                    if truthy(prop(drafts, "length")) {
                      ({
                        status = v("Save or undo the current drafts first.")
                        status
                      })
                      |> ignore
                      return v(false)
                    }
                    let attempted = wrap_exception(() => {
                      assignments(
                        sequence(
                          spread([
                            v(call(global_value("Array"), "from", [plans])),
                            sequence([plan]),
                          ]).cast(),
                        ),
                      )
                      |> ignore
                      let recorded : V = make(global_value("Set"), [
                        call(saved, "map", [
                          v((row : V) => prop(row, "reference")),
                        ]),
                      ])
                      if truthy(
                          call(prop(plan, "attempts"), "some", [
                            v((a : V) => {
                              call(recorded, "has", [prop(a, "reference")])
                            }),
                          ]),
                        ) {
                        return throw_value(make(global_value("Error"), []))
                      }
                      fallthrough
                    })
                    match attempted {
                      Ok(value) => if !same(value, fallthrough) { return value }
                      Err(thrown) => {
                        ignore(thrown)
                        ({
                          status = v(
                            "Use a unique plan name and at least one new attempt reference.",
                          )
                          status
                        })
                        |> ignore
                        return v(false)
                      }
                    }
                    ({
                      plan_draft = plan
                      plan_draft
                    })
                    |> ignore
                    ({
                      status = v("")
                      status
                    })
                    |> ignore
                    return v(true)
                  }),
                ),
                (
                  "add",
                  v((row : V, arg_1 : V) => {
                    let planned : V = default_value(arg_1, () => v(false))
                    if truthy(
                        fallback(fallback(busy, () => plan_draft), () => {
                          v(!truthy(valid(row)))
                        }),
                      ) {
                      return v(false)
                    }
                    let expected : V = call(refs, "get", [
                      prop(row, "reference"),
                    ])
                    if truthy(
                        fallback(
                          v(!same(v(!truthy(v(!truthy(expected)))), planned)),
                          () => {
                            then_value(planned, () => {
                              v(
                                !truthy(
                                  invoke(matches.val, [
                                    row,
                                    expected,
                                    sequence(
                                      spread([
                                        v(
                                          call(global_value("Array"), "from", [
                                            conditions.val,
                                          ]),
                                        ),
                                        sequence([v("source")]),
                                      ]).cast(),
                                    ),
                                  ]),
                                ),
                              )
                            })
                          },
                        ),
                      ) {
                      ({
                        status = v("Use a unique attempt reference.")
                        status
                      })
                      |> ignore
                      return v(false)
                    }
                    if truthy(
                        call(invoke(rows, []), "some", [
                          v((other : V) => {
                            v(
                              same(
                                prop(other, "reference"),
                                prop(row, "reference"),
                              ),
                            )
                          }),
                        ]),
                      ) {
                      ({
                        status = v("Use a unique attempt reference.")
                        status
                      })
                      |> ignore
                      return v(false)
                    }
                    call(drafts, "push", [row]) |> ignore
                    ({
                      status = v("")
                      status
                    })
                    |> ignore
                    return v(true)
                  }),
                ),
                (
                  "undo",
                  v(() => {
                    if truthy(busy) {
                      return undef()
                    }
                    if truthy(plan_draft) {
                      ({
                        plan_draft = absent
                        plan_draft
                      })
                      |> ignore
                    } else {
                      call(drafts, "pop", []) |> ignore
                    }
                    ({
                      status = v("")
                      status
                    })
                    |> ignore
                    undef()
                  }),
                ),
              ]),
              "busy",
              v(() => { return busy }),
            ),
            "drafts",
            v(() => { return prop(drafts, "length") }),
          ),
          "savedReferences",
          v(() => {
            return make(global_value("Set"), [
              call(saved, "map", [v((row : V) => prop(row, "reference"))]),
            ])
          }),
        ),
        "plans",
        v(() => { return plans }),
      ),
      "planDraft",
      v(() => { return plan_draft }),
    ),
    "assignments",
    v(() => { return refs }),
  )
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  conditions.val = sequence([v("object"), v("route"), v("finish")])
  attempt_fields.val = sequence(
    spread([
      sequence([v("reference")]),
      v(call(global_value("Array"), "from", [conditions.val])),
    ]).cast(),
  )
  sources.val = sequence([v("Manual"), v("Simpler platform"), v("Physical T1")])
  keys.val = sequence(
    spread([
      v(call(global_value("Array"), "from", [attempt_fields.val])),
      sequence([v("source")]),
      sequence([v("failure_stage")]),
      sequence([v("completed")]),
      sequence([v("minutes")]),
      sequence([v("interventions")]),
    ]).cast(),
  )
  conflict.val = v(
    "Attempt reference already saved with different details. Undo the entry and use a new reference.",
  )
  plan_conflict.val = v(
    "Plan name or reference already in use. Undo the draft and refresh.",
  )
  read_failed.val = v("Unable to load attempts. Refresh to try again.")
  named.val = v((value : V) => {
    then_value(
      then_value(
        then_value(v(same(v(type_name(value)), v("string"))), () => {
          v(same(call(value, "trim", []), value))
        }),
        () => v(scalar(value, "length") > 0.0),
      ),
      () => v(scalar(value, "length") <= 180.0),
    )
  })
  matches.val = v((a : V, b : V, fields : V) => {
    call(fields, "every", [v((k : V) => v(same(lookup(a, k), lookup(b, k))))])
  })
  obj([
    ("conditions", conditions.val),
    ("attemptFields", attempt_fields.val),
    ("sources", sources.val),
    ("assignments", v(assignments)),
    ("attemptBook", v(attempt_book)),
  ])
}
