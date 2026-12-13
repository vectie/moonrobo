///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  exists,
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
  optional_invoke,
  type_name,
  wait,
  promise,
  scalar,
  throw_value,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
fn job_summary(rows : V) -> V {
  let counts : V = make(global_value("Map"), [])
  for row in entries(rows) {
    let group : V = coalesce(call(counts, "get", [prop(row, "source")]), () => {
      obj([
        ("scheduled", v(0)),
        ("completed", v(0)),
        ("minutes", v(0)),
        ("interventions", v(0)),
        ("failures", obj([])),
      ])
    })
    ({
      let prior = prop(group, "scheduled")
      put(group, "scheduled", combine(prop(group, "scheduled"), v(1))) |> ignore
      prior
    })
    |> ignore
    if truthy(prop(row, "completed")) {
      ({
        let prior = prop(group, "completed")
        put(group, "completed", combine(prop(group, "completed"), v(1)))
        |> ignore
        prior
      })
      |> ignore
    } else {
      put(
        prop(group, "failures"),
        string(prop(row, "failure_stage")),
        combine(
          fallback(
            lookup(prop(group, "failures"), prop(row, "failure_stage")),
            () => v(0),
          ),
          v(1),
        ),
      )
      |> ignore
    }
    for key in entries(sequence([v("minutes"), v("interventions")])) {
      let value : V = lookup(row, key)
      if truthy(
          fallback(v(!exists(value)), () => v(!exists(lookup(group, key)))),
        ) {
        put(group, string(key), absent) |> ignore
      } else if truthy(
          fallback(
            fallback(
              v(!truthy(call(global_value("Number"), "isFinite", [value]))),
              () => v(number(value) < 0.0),
            ),
            () => {
              then_value(v(same(key, v("interventions"))), () => {
                v(!truthy(call(global_value("Number"), "isInteger", [value])))
              })
            },
          ),
        ) {
        return throw_value(make(global_value("Error"), [v("Invalid workload")]))
      } else {
        put(group, string(key), combine(lookup(group, key), value)) |> ignore
      }
    }
    call(counts, "set", [prop(row, "source"), group]) |> ignore
  }
  return call(global_value("Object"), "fromEntries", [counts])
}

///|
fn plan_review(plan : V, recorded : V) -> V {
  let rows : V = sequence([])
  let missing : V = sequence([])
  let scheduled : V = make(global_value("Map"), [])
  for attempt in entries(prop(plan, "attempts")) {
    let group_1272 : V = attempt
    let reference : V = prop(group_1272, "reference")
    let source : V = prop(group_1272, "source")
    let row : V = call(recorded, "get", [reference])
    call(scheduled, "set", [
      source,
      combine(coalesce(call(scheduled, "get", [source]), () => v(0)), v(1)),
    ])
    |> ignore
    if truthy(v(!truthy(row))) {
      call(missing, "push", [reference]) |> ignore
    } else {
      call(rows, "push", [row]) |> ignore
    }
  }
  let totals : V = job_summary(rows)
  let summary : V = obj([])
  for element_1538 in entries(scheduled) {
    let group_1538 : V = element_1538
    let source : V = opt(group_1538, "0")
    let count : V = opt(group_1538, "1")
    let group : V = coalesce(lookup(totals, source), () => {
      obj([
        ("scheduled", v(0)),
        ("completed", v(0)),
        ("minutes", absent),
        ("interventions", absent),
        ("failures", obj([])),
      ])
    })
    put(
      summary,
      string(source),
      merge([
        obj([]),
        group,
        obj([
          ("scheduled", count),
          ("recorded", prop(group, "scheduled")),
          ("missing", v(number(count) - number(prop(group, "scheduled")))),
          (
            "minutes_per_completion",
            if truthy(
                fallback(
                  fallback(prop(missing, "length"), () => {
                    v(!truthy(prop(group, "completed")))
                  }),
                  () => v(!exists(prop(group, "minutes"))),
                ),
              ) {
              absent
            } else {
              v(
                number(prop(group, "minutes")) /
                number(prop(group, "completed")),
              )
            },
          ),
        ]),
      ]),
    )
    |> ignore
  }
  return merge([
    obj([]),
    plan,
    obj([("missing", missing), ("summary", summary)]),
  ])
}

///|
fn job_review(jobs : V, observations : V, arg_2 : V) -> V {
  let plans : V = default_value(arg_2, () => sequence([]))
  let expected : V = sequence([
    sequence([v("complete"), v("")]),
    sequence([v("missed-grasp"), v("pick")]),
    sequence([v("interrupted"), v("carry")]),
  ])
  let simulated : V = call(jobs, "map", [
    v((job : V) => {
      let trace : V = prop(job, "object_trace")
      let known : V = then_value(
        then_value(v(number(opt(trace, "length")) >= 4.0), () => {
          v(
            same(
              prop(trace, "length"),
              opt(prop(job, "observations"), "length"),
            ),
          )
        }),
        () => {
          call(trace, "every", [
            v((o : V) => {
              then_value(
                then_value(
                  then_value(
                    then_value(
                      then_value(o, () => {
                        call(global_value("Number"), "isFinite", [
                          prop(o, "x_um"),
                        ])
                      }),
                      () => {
                        call(global_value("Number"), "isFinite", [
                          prop(o, "y_um"),
                        ])
                      },
                    ),
                    () => {
                      call(global_value("Number"), "isFinite", [prop(o, "z_um")])
                    },
                  ),
                  () => {
                    v(same(v(type_name(prop(o, "supported"))), v("boolean")))
                  },
                ),
                () => v(same(v(type_name(prop(o, "contact"))), v("boolean"))),
              )
            }),
          ])
        },
      )
      let result_value : V = if truthy(known) {
        job
      } else {
        merge([
          obj([]),
          job,
          obj([
            ("completed", v(false)),
            ("failure_stage", v("unknown")),
            ("stopped", v(false)),
          ]),
        ])
      }
      return merge([
        obj([]),
        result_value,
        obj([("source", v("T1 simulation"))]),
      ])
    }),
  ])
  let passed : V = then_value(
    v(same(prop(simulated, "length"), prop(expected, "length"))),
    () => {
      call(expected, "every", [
        v((arg_0 : V, index : V) => {
          let group_2715 : V = arg_0
          let scenario : V = opt(group_2715, "0")
          let stage : V = opt(group_2715, "1")
          let job : V = lookup(simulated, index)
          return then_value(
            then_value(
              then_value(v(same(prop(job, "scenario"), scenario)), () => {
                v(same(prop(job, "failure_stage"), stage))
              }),
              () => v(same(prop(job, "completed"), v(!truthy(stage)))),
            ),
            () => prop(job, "stopped"),
          )
        }),
      ])
    },
  )
  let attempts : V = sequence(
    spread([
      v(call(global_value("Array"), "from", [simulated])),
      v(call(global_value("Array"), "from", [observations])),
    ]).cast(),
  )
  let groups : V = make(global_value("Map"), [])
  let assigned : V = invoke(
    prop(prop(api_bindings, "dependency_2"), "assignments"),
    [plans],
  )
  let recorded : V = make(global_value("Map"), [])
  for row in entries(observations) {
    let plan : V = call(assigned, "get", [prop(row, "reference")])
    if truthy(plan) {
      if truthy(
          fallback(
            fallback(call(recorded, "has", [prop(row, "reference")]), () => {
              v(!same(prop(row, "source"), prop(plan, "source")))
            }),
            () => {
              call(
                prop(prop(api_bindings, "dependency_2"), "conditions"),
                "some",
                [v((k : V) => v(!same(lookup(row, k), lookup(plan, k))))],
              )
            },
          ),
        ) {
        return throw_value(
          make(global_value("Error"), [v("Observation conflicts with plan")]),
        )
      }
      call(recorded, "set", [prop(row, "reference"), row]) |> ignore
      continue
    }
    let group_3535 : V = row
    let object_value : V = prop(group_3535, "object")
    let route : V = prop(group_3535, "route")
    let finish : V = prop(group_3535, "finish")
    let key : V = call(global_value("JSON"), "stringify", [
      sequence([object_value, route, finish]),
    ])
    if truthy(v(!truthy(call(groups, "has", [key])))) {
      call(groups, "set", [
        key,
        obj([
          ("object", object_value),
          ("route", route),
          ("finish", finish),
          ("rows", sequence([])),
        ]),
      ])
      |> ignore
    }
    call(prop(call(groups, "get", [key]), "rows"), "push", [row]) |> ignore
  }
  let comparisons : V = call(global_value("Array"), "from", [
    call(groups, "values", []),
    v((arg_0 : V) => {
      let group_3792 : V = arg_0
      let object_value : V = prop(group_3792, "object")
      let route : V = prop(group_3792, "route")
      let finish : V = prop(group_3792, "finish")
      let rows : V = prop(group_3792, "rows")
      obj([
        ("object", object_value),
        ("route", route),
        ("finish", finish),
        (
          "references",
          call(rows, "map", [v((row : V) => prop(row, "reference"))]),
        ),
        ("summary", job_summary(rows)),
      ])
    }),
  ])
  return obj([
    ("format", v("moonrobo.job-review.v1")),
    ("task", v("pick-carry-place")),
    ("passed", passed),
    ("expected", expected),
    ("attempts", attempts),
    ("summary", job_summary(attempts)),
    ("comparisons", comparisons),
    (
      "plans",
      call(plans, "map", [v((plan : V) => plan_review(plan, recorded))]),
    ),
  ])
}

///|
let outcomes : Ref[V] = Ref(undef())

///|
let stages : Ref[V] = Ref(undef())

///|
fn render_object_trace(body : V, attempts : V) -> V {
  let names : V = obj([
    ("complete", v("In reach")),
    ("missed-grasp", v("Out of reach")),
    ("interrupted", v("Interrupted")),
  ])
  call(body, "replaceChildren", []) |> ignore
  for job in entries(attempts) {
    let row : V = call(body, "insertRow", [])
    put(
      call(row, "insertCell", []),
      "textContent",
      lookup(names, prop(job, "scenario")),
    )
    |> ignore
    if truthy(v(same(prop(job, "failure_stage"), v("unknown")))) {
      let cell : V = call(row, "insertCell", [])
      put(cell, "colSpan", v(4)) |> ignore
      put(cell, "textContent", v("Object unobserved")) |> ignore
      continue
    }
    let trace : V = prop(job, "object_trace")
    let end : V = call(trace, "at", [v(-1.0)])
    put(
      call(row, "insertCell", []),
      "textContent",
      combine(
        combine(prop(lookup(trace, v(0)), "x_um"), v(" → ")),
        prop(end, "x_um"),
      ),
    )
    |> ignore
    put(
      call(row, "insertCell", []),
      "textContent",
      call(
        global_value("Math"),
        "max",
        spread([
          v(
            call(global_value("Array"), "from", [
              call(trace, "map", [v((o : V) => prop(o, "z_um"))]),
            ]),
          ),
        ]).cast(),
      ),
    )
    |> ignore
    put(
      call(row, "insertCell", []),
      "textContent",
      if truthy(prop(end, "supported")) {
        v("Table")
      } else if truthy(prop(end, "contact")) {
        v("Gripper")
      } else {
        v("Object unobserved")
      },
    )
    |> ignore
    put(
      call(row, "insertCell", []),
      "textContent",
      if truthy(prop(job, "recovery_required")) {
        v("Recovery required")
      } else {
        lookup(outcomes.val, prop(job, "failure_stage"))
      },
    )
    |> ignore
  }
  undef()
}

///|
fn render_failures(cell : V, failures : V) -> V {
  let entries_value : V = call(global_value("Object"), "entries", [failures])
  if truthy(v(!truthy(prop(entries_value, "length")))) {
    put(cell, "textContent", v("—")) |> ignore
  }
  for element_5454 in entries(entries_value) {
    let group_5454 : V = element_5454
    let key : V = opt(group_5454, "0")
    let count : V = opt(group_5454, "1")
    let label : V = call(prop(cell, "ownerDocument"), "createElement", [
      v("span"),
    ])
    put(label, "textContent", lookup(stages.val, key)) |> ignore
    if truthy(call(cell, "hasChildNodes", [])) {
      call(cell, "append", [
        call(prop(cell, "ownerDocument"), "createElement", [v("br")]),
      ])
      |> ignore
    }
    call(cell, "append", [label, combine(v(" × "), count)]) |> ignore
  }
  undef()
}

///|
fn render_plan(body : V, plan : V) -> V {
  call(body, "replaceChildren", []) |> ignore
  put(
    prop(call(body, "closest", [v("table")]), "caption"),
    "textContent",
    call(
      sequence([
        prop(plan, "name"),
        prop(plan, "object"),
        prop(plan, "route"),
        prop(plan, "finish"),
      ]),
      "join",
      [v(" · ")],
    ),
  )
  |> ignore
  fn header(row : V, text : V, scope : V) -> V {
    let th : V = call(prop(body, "ownerDocument"), "createElement", [v("th")])
    put(th, "scope", scope) |> ignore
    put(th, "textContent", text) |> ignore
    call(row, "append", [th]) |> ignore
    undef()
  }
  fn metric(text : V) -> V {
    let row : V = call(body, "insertRow", [])
    header(row, text, v("row")) |> ignore
    return row
  }
  let sources : V = call(body, "insertRow", [])
  header(sources, v("Source"), v("col")) |> ignore
  let completed : V = metric(v("Completed / scheduled"))
  let missing : V = metric(v("Missing reports"))
  let minutes : V = metric(v("Active minutes"))
  let interventions : V = metric(v("Interventions"))
  let cost : V = metric(v("Minutes per completion"))
  let failures : V = metric(v("Failures by stage"))
  let unreported : V = make(global_value("Set"), [prop(plan, "missing")])
  for
    element_6700 in entries(
      call(global_value("Object"), "entries", [prop(plan, "summary")]),
    ) {
    let group_6700 : V = element_6700
    let source : V = opt(group_6700, "0")
    let group : V = opt(group_6700, "1")
    header(sources, source, v("col")) |> ignore
    put(
      call(completed, "insertCell", []),
      "textContent",
      combine(
        combine(prop(group, "completed"), v(" / ")),
        prop(group, "scheduled"),
      ),
    )
    |> ignore
    let pending : V = call(missing, "insertCell", [])
    put(pending, "textContent", prop(group, "missing")) |> ignore
    if truthy(prop(group, "missing")) {
      let refs : V = call(prop(plan, "attempts"), "filter", [
        v((a : V) => {
          then_value(v(same(prop(a, "source"), source)), () => {
            call(unreported, "has", [prop(a, "reference")])
          })
        }),
      ])
      call(pending, "setAttribute", [v("translate"), v("no")]) |> ignore
      call(pending, "append", [
        combine(
          combine(
            v(" ("),
            call(
              call(refs, "map", [v((a : V) => prop(a, "reference"))]),
              "join",
              [v(", ")],
            ),
          ),
          v(")"),
        ),
      ])
      |> ignore
    }
    put(
      call(minutes, "insertCell", []),
      "textContent",
      coalesce(prop(group, "minutes"), () => v("—")),
    )
    |> ignore
    put(
      call(interventions, "insertCell", []),
      "textContent",
      coalesce(prop(group, "interventions"), () => v("—")),
    )
    |> ignore
    put(
      call(cost, "insertCell", []),
      "textContent",
      coalesce(prop(group, "minutes_per_completion"), () => v("—")),
    )
    |> ignore
    render_failures(call(failures, "insertCell", []), prop(group, "failures"))
    |> ignore
  }
  undef()
}

///|
fn render_workload(body : V, groups : V, simulated : V) -> V {
  call(body, "replaceChildren", []) |> ignore
  fn summary(rows : V) -> V {
    for element_7584 in entries(call(global_value("Object"), "entries", [rows])) {
      let group_7584 : V = element_7584
      let source : V = opt(group_7584, "0")
      let group : V = opt(group_7584, "1")
      let row : V = call(body, "insertRow", [])
      let values : V = sequence([
        source,
        combine(
          combine(prop(group, "completed"), v(" / ")),
          prop(group, "scheduled"),
        ),
        prop(group, "minutes"),
        prop(group, "interventions"),
      ])
      for value in entries(values) {
        put(
          call(row, "insertCell", []),
          "textContent",
          coalesce(value, () => v("—")),
        )
        |> ignore
      }
      render_failures(call(row, "insertCell", []), prop(group, "failures"))
      |> ignore
    }
    undef()
  }
  if truthy(simulated) {
    summary(obj([("T1 simulation", simulated)])) |> ignore
  }
  for group in entries(groups) {
    let cell : V = call(call(body, "insertRow", []), "insertCell", [])
    put(cell, "colSpan", v(5)) |> ignore
    call(cell, "setAttribute", [v("translate"), v("no")]) |> ignore
    put(
      cell,
      "textContent",
      call(
        sequence([
          prop(group, "object"),
          prop(group, "route"),
          prop(group, "finish"),
        ]),
        "join",
        [v(" · ")],
      ),
    )
    |> ignore
    summary(prop(group, "summary")) |> ignore
  }
  undef()
}

///|
fn render_attempts(body : V, book : V) -> V {
  let doc : V = prop(body, "ownerDocument")
  let observations : V = call(book, "rows", [])
  call(body, "replaceChildren", []) |> ignore
  for element_8385 in entries(call(observations, "entries", [])) {
    let group_8385 : V = element_8385
    let i : V = opt(group_8385, "0")
    let attempt : V = opt(group_8385, "1")
    let tr : V = call(body, "insertRow", [])
    for
      key in entries(prop(prop(api_bindings, "dependency_2"), "attemptFields")) {
      let cell : V = call(tr, "insertCell", [])
      if truthy(
          then_value(v(same(key, v("reference"))), () => {
            v(
              number(i) >=
              scalar(observations, "length") - number(prop(book, "drafts")),
            )
          }),
        ) {
        let label : V = call(doc, "createElement", [v("span")])
        put(label, "textContent", v("Unsaved")) |> ignore
        call(cell, "append", [label, v(" ")]) |> ignore
      }
      let raw_value : V = call(doc, "createElement", [v("span")])
      call(raw_value, "setAttribute", [v("translate"), v("no")]) |> ignore
      put(raw_value, "textContent", lookup(attempt, key)) |> ignore
      call(cell, "append", [raw_value]) |> ignore
    }
    let plan : V = call(tr, "insertCell", [])
    call(plan, "setAttribute", [v("translate"), v("no")]) |> ignore
    put(
      plan,
      "textContent",
      coalesce(
        opt(
          call(prop(book, "assignments"), "get", [prop(attempt, "reference")]),
          "name",
        ),
        () => v("—"),
      ),
    )
    |> ignore
    put(call(tr, "insertCell", []), "textContent", prop(attempt, "source"))
    |> ignore
    put(
      call(tr, "insertCell", []),
      "textContent",
      lookup(outcomes.val, prop(attempt, "failure_stage")),
    )
    |> ignore
    put(call(tr, "insertCell", []), "textContent", prop(attempt, "minutes"))
    |> ignore
    put(
      call(tr, "insertCell", []),
      "textContent",
      prop(attempt, "interventions"),
    )
    |> ignore
  }
  undef()
}

///|
let reference_fields : Ref[V] = Ref(undef())

///|
fn comparison_form(form : V, view : V, render : V, choose_plan : V) -> V {
  let group_9543 : V = view
  let book : V = prop(group_9543, "book")
  let field : V = v((key : V) => {
    call(prop(form, "elements"), "namedItem", [key])
  })
  let entry : V = invoke(field, [v("entry")])
  let mut staged : V = absent
  let selected : V = v(() => {
    if truthy(call(prop(entry, "value"), "startsWith", [v("ref:")])) {
      call(prop(entry, "value"), "slice", [v(4)])
    } else {
      v("")
    }
  })
  let names : V = v((fields : V) => {
    call(global_value("Object"), "fromEntries", [
      call(fields, "map", [
        v((key : V) => {
          sequence([key, call(prop(invoke(field, [key]), "value"), "trim", [])])
        }),
      ]),
    ])
  })
  let plan_keys : V = sequence(
    spread([
      sequence([v("plan")]),
      v(call(global_value("Array"), "from", [reference_fields.val])),
    ]).cast(),
  )
  let observed_keys : V = sequence([
    v("source"),
    v("reference"),
    v("stage"),
    v("minutes"),
    v("interventions"),
  ])
  fn mode() -> V {
    let choosing : V = v(same(prop(entry, "value"), v("choose")))
    let planning : V = v(same(prop(entry, "value"), v("plan")))
    let reference : V = invoke(selected, [])
    let assignment : V = call(prop(book, "assignments"), "get", [reference])
    for
      k in entries(
        sequence(
          spread([
            v(call(global_value("Array"), "from", [plan_keys])),
            v(call(global_value("Array"), "from", [observed_keys])),
            v(
              call(global_value("Array"), "from", [
                prop(prop(api_bindings, "dependency_2"), "conditions"),
              ]),
            ),
          ]).cast(),
        ),
      ) {
      let input : V = invoke(field, [k])
      let hidden : V = fallback(choosing, () => {
        if truthy(call(plan_keys, "includes", [k])) {
          v(!truthy(planning))
        } else {
          then_value(call(observed_keys, "includes", [k]), () => planning)
        }
      })
      let bound : V = then_value(v(!truthy(v(!truthy(assignment)))), () => {
        call(
          sequence(
            spread([
              v(
                call(global_value("Array"), "from", [
                  prop(prop(api_bindings, "dependency_2"), "attemptFields"),
                ]),
              ),
              sequence([v("source")]),
            ]).cast(),
          ),
          "includes",
          [k],
        )
      })
      put(prop(input, "parentElement"), "hidden", fallback(hidden, () => bound))
      |> ignore
      put(input, "disabled", fallback(hidden, () => bound)) |> ignore
    }
    if truthy(assignment) {
      put(invoke(field, [v("reference")]), "value", reference) |> ignore
      for
        key in entries(
          sequence(
            spread([
              v(
                call(global_value("Array"), "from", [
                  prop(prop(api_bindings, "dependency_2"), "conditions"),
                ]),
              ),
              sequence([v("source")]),
            ]).cast(),
          ),
        ) {
        put(invoke(field, [key]), "value", lookup(assignment, key)) |> ignore
      }
    }
    put(
      call(form, "querySelector", [v("[data-assigned]")]),
      "hidden",
      v(!truthy(assignment)),
    )
    |> ignore
    put(
      call(form, "querySelector", [v("[data-assigned-source]")]),
      "textContent",
      coalesce(opt(assignment, "source"), () => v("")),
    )
    |> ignore
    put(
      call(form, "querySelector", [v("[data-assigned-conditions]")]),
      "textContent",
      if truthy(assignment) {
        call(
          call(prop(prop(api_bindings, "dependency_2"), "conditions"), "map", [
            v((k : V) => lookup(assignment, k)),
          ]),
          "join",
          [v(" · ")],
        )
      } else {
        v("")
      },
    )
    |> ignore
    put(
      call(form, "querySelector", [v("[data-plan-hint]")]),
      "hidden",
      v(!truthy(planning)),
    )
    |> ignore
    put(
      call(form, "querySelector", [v("[data-effort]")]),
      "hidden",
      fallback(planning, () => choosing),
    )
    |> ignore
    put(call(form, "querySelector", [v("[type=submit]")]), "hidden", choosing)
    |> ignore
    put(
      call(form, "querySelector", [v("[type=submit]")]),
      "textContent",
      if truthy(planning) {
        v("Add plan")
      } else {
        v("Add attempt")
      },
    )
    |> ignore
    undef()
  }
  fn remember_input() -> V {
    put(
      view,
      "input",
      call(global_value("Object"), "fromEntries", [
        call(
          call(
            call(global_value("Array"), "from", [prop(form, "elements")]),
            "filter",
            [v((el : V) => prop(el, "name"))],
          ),
          "map",
          [v((el : V) => sequence([prop(el, "name"), prop(el, "value")]))],
        ),
      ]),
    )
    |> ignore
    undef()
  }
  call(form, "addEventListener", [
    v("input"),
    v((event : V) => {
      if truthy(v(!same(prop(event, "target"), entry))) {
        remember_input() |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  fn change_entry(next : V, done : V) -> V {
    promise(() => {
      if truthy(prop(view, "input")) {
        @host.checked(() => {
          put(entry, "value", prop(prop(view, "input"), "entry"))
        })
        |> ignore
        if truthy(v(same(prop(entry, "value"), next))) {
          return @host.checked(() => optional_invoke(done, []))
        }
        if truthy(
            v(
              !truthy(
                wait(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_1"), "askToDiscard"),
                    [
                      prop(form, "ownerDocument"),
                      v("Discard the unfinished entry and switch reports?"),
                    ],
                  )
                }),
              ),
            ),
          ) {
          return undef()
        }
        @host.checked(() => put(view, "input", absent)) |> ignore
        @host.checked(() => call(form, "reset", [])) |> ignore
      }
      @host.checked(() => put(entry, "value", next)) |> ignore
      @host.checked(() => put(invoke(field, [v("reference")]), "value", v("")))
      |> ignore
      @host.checked(() => mode()) |> ignore
      let plan : V = @host.checked(() => {
        call(prop(book, "assignments"), "get", [invoke(selected, [])])
      })
      if truthy(plan) {
        @host.checked(() => invoke(choose_plan, [prop(plan, "name")])) |> ignore
      }
      @host.checked(() => optional_invoke(done, [])) |> ignore
      undef()
    })
  }
  put(entry, "onchange", v(() => change_entry(prop(entry, "value"), undef())))
  |> ignore
  put(
    form,
    "onsubmit",
    v((event : V) => {
      call(event, "preventDefault", []) |> ignore
      if truthy(v(same(prop(entry, "value"), v("choose")))) {
        return undef()
      }
      let before : V = combine(
        prop(book, "drafts"),
        invoke(global_value("Number"), [
          v(!truthy(v(!truthy(prop(book, "planDraft"))))),
        ]),
      )
      if truthy(v(same(prop(entry, "value"), v("plan")))) {
        let attempts : V = call(reference_fields.val, "flatMap", [
          v((key : V, index : V) => {
            let text : V = call(prop(invoke(field, [key]), "value"), "trim", [])
            if truthy(v(!truthy(text))) {
              return sequence([])
            }
            return call(
              call(text, "split", [
                make(global_value("RegExp"), [v("[,，]"), v("")]),
              ]),
              "map",
              [
                v((ref_value : V) => {
                  obj([
                    ("reference", call(ref_value, "trim", [])),
                    (
                      "source",
                      lookup(
                        prop(prop(api_bindings, "dependency_2"), "sources"),
                        index,
                      ),
                    ),
                  ])
                }),
              ],
            )
          }),
        ])
        if truthy(
            call(book, "plan", [
              merge([
                obj([
                  (
                    "name",
                    call(prop(invoke(field, [v("plan")]), "value"), "trim", []),
                  ),
                ]),
                invoke(names, [
                  prop(prop(api_bindings, "dependency_2"), "conditions"),
                ]),
                obj([("attempts", attempts)]),
              ]),
            ]),
          ) {
          put(view, "input", absent) |> ignore
        }
      } else {
        let failure_stage : V = prop(invoke(field, [v("stage")]), "value")
        let added : V = call(book, "add", [
          merge([
            obj([]),
            invoke(names, [
              prop(prop(api_bindings, "dependency_2"), "attemptFields"),
            ]),
            obj([
              ("source", prop(invoke(field, [v("source")]), "value")),
              ("failure_stage", failure_stage),
              ("completed", v(!truthy(failure_stage))),
              ("minutes", prop(invoke(field, [v("minutes")]), "valueAsNumber")),
              (
                "interventions",
                prop(invoke(field, [v("interventions")]), "valueAsNumber"),
              ),
            ]),
          ]),
          v(!truthy(v(!truthy(invoke(selected, []))))),
        ])
        if truthy(added) {
          put(view, "input", absent) |> ignore
          put(invoke(field, [v("reference")]), "value", v("")) |> ignore
          put(invoke(field, [v("stage")]), "value", v("")) |> ignore
          put(invoke(field, [v("minutes")]), "value", v("")) |> ignore
          put(invoke(field, [v("interventions")]), "value", v("")) |> ignore
        }
      }
      invoke(render, []) |> ignore
      if truthy(
          v(
            number(
              combine(
                prop(book, "drafts"),
                invoke(global_value("Number"), [
                  v(!truthy(v(!truthy(prop(book, "planDraft"))))),
                ]),
              ),
            ) >
            number(before),
          ),
        ) {
        call(
          call(call(form, "closest", [v("[data-job]")]), "querySelector", [
            v("[data-book]"),
          ]),
          "focus",
          [],
        )
        |> ignore
      }
      undef()
    }),
  )
  |> ignore
  fn update_form(reviews : V) -> V {
    let previous : V = coalesce(opt(prop(view, "input"), "entry"), () => {
      prop(entry, "value")
    })
    call(call(entry, "querySelectorAll", [v("optgroup")]), "forEach", [
      v((node : V) => call(node, "remove", [])),
    ])
    |> ignore
    for plan in entries(reviews) {
      if truthy(v(!truthy(prop(prop(plan, "missing"), "length")))) {
        continue
      }
      let group : V = call(prop(form, "ownerDocument"), "createElement", [
        v("optgroup"),
      ])
      call(group, "setAttribute", [v("translate"), v("no")]) |> ignore
      put(group, "label", prop(plan, "name")) |> ignore
      for ref_value in entries(prop(plan, "missing")) {
        let option : V = call(prop(form, "ownerDocument"), "createElement", [
          v("option"),
        ])
        put(option, "value", combine(v("ref:"), ref_value)) |> ignore
        put(option, "textContent", ref_value) |> ignore
        call(group, "append", [option]) |> ignore
      }
      call(entry, "append", [group]) |> ignore
    }
    put(entry, "value", previous) |> ignore
    if truthy(prop(view, "input")) {
      for
        element_13941 in entries(
          call(global_value("Object"), "entries", [prop(view, "input")]),
        ) {
        let group_13941 : V = element_13941
        let key : V = opt(group_13941, "0")
        let value : V = opt(group_13941, "1")
        put(invoke(field, [key]), "value", value) |> ignore
      }
    }
    if truthy(v(same(prop(entry, "selectedIndex"), v(-1.0)))) {
      put(
        entry,
        "value",
        if truthy(call(previous, "startsWith", [v("ref:")])) {
          v("choose")
        } else {
          v("")
        },
      )
      |> ignore
      put(invoke(field, [v("reference")]), "value", v("")) |> ignore
    }
    if truthy(
        then_value(v(same(prop(entry, "value"), v("choose"))), () => {
          v(
            !truthy(
              call(reviews, "some", [
                v((p : V) => {
                  then_value(v(same(prop(p, "name"), prop(view, "active"))), () => {
                    prop(prop(p, "missing"), "length")
                  })
                }),
              ]),
            ),
          )
        }),
      ) {
      put(entry, "value", v("")) |> ignore
    }
    if truthy(prop(book, "planDraft")) {
      let plan : V = prop(book, "planDraft")
      put(entry, "value", v("plan")) |> ignore
      put(invoke(field, [v("plan")]), "value", prop(plan, "name")) |> ignore
      for key in entries(prop(prop(api_bindings, "dependency_2"), "conditions")) {
        put(invoke(field, [key]), "value", lookup(plan, key)) |> ignore
      }
      call(reference_fields.val, "forEach", [
        v((key : V, i : V) => {
          put(
            invoke(field, [key]),
            "value",
            call(
              call(
                call(prop(plan, "attempts"), "filter", [
                  v((a : V) => {
                    v(
                      same(
                        prop(a, "source"),
                        lookup(
                          prop(prop(api_bindings, "dependency_2"), "sources"),
                          i,
                        ),
                      ),
                    )
                  }),
                ]),
                "map",
                [v((a : V) => prop(a, "reference"))],
              ),
              "join",
              [v(", ")],
            ),
          )
          |> ignore
          undef()
        }),
      ])
      |> ignore
    } else if truthy(
        then_value(staged, () => {
          call(prop(book, "plans"), "some", [
            v((plan : V) => v(same(prop(plan, "name"), prop(staged, "name")))),
          ])
        }),
      ) {
      call(form, "reset", []) |> ignore
    }
    ({
      staged = prop(book, "planDraft")
      staged
    })
    |> ignore
    mode() |> ignore
    undef()
  }
  return obj([("changeEntry", v(change_entry)), ("updateForm", v(update_form))])
}

///|
fn saved_comparison(view : V) -> V {
  let group_15003 : V = view
  let book : V = prop(group_15003, "book")
  let name : V = prop(group_15003, "active")
  let read : V = prop(group_15003, "read")
  if truthy(fallback(v(!truthy(name)), () => v(same(read, v("idle"))))) {
    return absent
  }
  let plan : V = call(prop(book, "plans"), "find", [
    v((p : V) => v(same(prop(p, "name"), name))),
  ])
  if truthy(fallback(v(!same(read, v("ready"))), () => v(!truthy(plan)))) {
    return obj([
      ("name", name),
      (
        "status",
        if truthy(v(same(read, v("ready")))) {
          v("missing")
        } else {
          v("error")
        },
      ),
    ])
  }
  let saved : V = prop(book, "savedReferences")
  let scheduled : V = prop(prop(plan, "attempts"), "length")
  let recorded : V = prop(
    call(prop(plan, "attempts"), "filter", [
      v((a : V) => call(saved, "has", [prop(a, "reference")])),
    ]),
    "length",
  )
  return obj([
    ("name", name),
    ("status", v("ready")),
    ("scheduled", scheduled),
    ("recorded", recorded),
    ("missing", v(number(scheduled) - number(recorded))),
    ("complete", v(same(recorded, scheduled))),
  ])
}

///|
fn review_panels(app : V, host_url : V, arg_2 : V, arg_3 : V) -> V {
  let fetch_impl : V = default_value(arg_2, () => global_value("fetch"))
  let group_15573 : V = default_value(arg_3, () => obj([]))
  let remember : V = prop(group_15573, "remember")
  let changed : V = prop(group_15573, "changed")
  let mut mount : V = undef()
  let doc : V = prop(app, "ownerDocument")
  let fresh : V = v(() => {
    obj([
      (
        "book",
        invoke(prop(prop(api_bindings, "dependency_2"), "attemptBook"), [
          host_url, fetch_impl,
        ]),
      ),
      ("active", v("")),
      ("read", v("idle")),
      ("pending", absent),
      ("input", absent),
    ])
  })
  let mut view : V = invoke(fresh, [])
  let mut current : V = absent
  fn choose_plan(name : V) -> V {
    put(view, "active", name) |> ignore
    let summary : V = saved_comparison(view)
    if truthy(v(same(opt(summary, "status"), v("ready")))) {
      optional_invoke(remember, [name]) |> ignore
    }
    optional_invoke(changed, [summary]) |> ignore
    optional_method(current, "showCoverage", []) |> ignore
    undef()
  }
  fn sync(arg_0 : V) -> V {
    let write : V = default_value(arg_0, () => v(false))
    if truthy(prop(view, "pending")) {
      return prop(view, "pending")
    }
    let target : V = view
    let group_16105 : V = target
    let book : V = prop(group_16105, "book")
    let new_plan : V = opt(prop(book, "planDraft"), "name")
    put(
      target,
      "pending",
      call(call(book, "sync", [write]), "then", [
        v((success : V) => {
          if truthy(v(!same(target, view))) {
            return absent
          }
          put(target, "pending", absent) |> ignore
          put(
            target,
            "read",
            if truthy(success) {
              v("ready")
            } else {
              v("error")
            },
          )
          |> ignore
          if truthy(
              then_value(then_value(success, () => new_plan), () => {
                v(!truthy(prop(book, "planDraft")))
              }),
            ) {
            put(target, "active", new_plan) |> ignore
            optional_invoke(remember, [new_plan]) |> ignore
          } else if truthy(
              then_value(
                then_value(
                  then_value(success, () => v(!truthy(prop(target, "active")))),
                  () => v(same(prop(prop(book, "plans"), "length"), v(1))),
                ),
                () => optional_method(current, "opened", []),
              ),
            ) {
            put(
              target,
              "active",
              prop(lookup(prop(book, "plans"), v(0)), "name"),
            )
            |> ignore
            optional_invoke(remember, [prop(target, "active")]) |> ignore
          }
          optional_method(current, "render", []) |> ignore
          let summary : V = saved_comparison(target)
          if truthy(summary) {
            optional_invoke(changed, [summary]) |> ignore
          }
          return summary
        }),
      ]),
    )
    |> ignore
    optional_method(current, "controls", []) |> ignore
    return prop(target, "pending")
  }
  fn restore(name : V) -> V {
    promise(() => {
      if truthy(v(!truthy(name))) {
        return absent
      }
      @host.checked(() => put(view, "active", name)) |> ignore
      return @host.checked(() => sync(undef()))
    })
  }
  fn open_plan(name : V) -> V {
    put(view, "active", name) |> ignore
    put(view, "queued", v(true)) |> ignore
    put(view, "showMissing", v(true)) |> ignore
    if truthy(opt(opt(current, "slot"), "isConnected")) {
      call(current, "open", []) |> ignore
    }
    undef()
  }
  fn has_draft() -> V {
    return v(
      !truthy(
        v(
          !truthy(
            fallback(
              fallback(prop(view, "input"), () => {
                prop(prop(view, "book"), "drafts")
              }),
              () => prop(prop(view, "book"), "planDraft"),
            ),
          ),
        ),
      ),
    )
  }
  fn reset() -> V {
    ({
      view = invoke(fresh, [])
      view
    })
    |> ignore
    if truthy(opt(opt(current, "slot"), "isConnected")) {
      invoke(mount, [prop(current, "slot")]) |> ignore
    } else {
      ({
        current = absent
        current
      })
      |> ignore
    }
    undef()
  }
  let mounted : V = make(global_value("WeakSet"), [])
  let attach : V = v((selector : V, mount : V) => {
    let slot : V = call(app, "querySelector", [selector])
    if truthy(then_value(slot, () => v(!truthy(call(mounted, "has", [slot]))))) {
      call(mounted, "add", [slot]) |> ignore
      invoke(mount, [slot]) |> ignore
    }
    undef()
  })
  mount = v((slot : V) => {
    let mut render : V = undef()
    let mut open_value : V = undef()
    let group_17523 : V = view
    let book : V = prop(group_17523, "book")
    put(
      slot,
      "innerHTML",
      v(
        "<section class=\"panel review-panel\">\n      <div class=\"panel-heading\"><h2>Review outcomes</h2></div>\n      <div class=\"panel-body\">\n        <details data-job class=\"t1-work\"><summary>T1 · Pick, carry and place</summary>\n          <p data-unavailable role=\"status\" hidden>Saved comparison unavailable. Choose another plan or refresh.</p>\n          <section data-planned hidden>\n            <label><span>Planned comparisons</span><select data-active-plan></select></label>\n            <div data-coverage hidden>\n              <span><span>Reports saved</span> <strong data-saved-count></strong></span>\n              <span data-missing-label><span>Missing reports</span> <strong data-missing-count></strong></span>\n              <span data-complete>All reports saved</span>\n            </div>\n            <div data-missing-refs></div>\n          </section>\n          <div data-actions>\n            <p data-book role=\"status\" tabindex=\"-1\"></p>\n            <button type=\"button\" data-save-attempts disabled>Save attempts to RoboBook</button>\n            <button type=\"button\" data-undo disabled>Undo last entry</button>\n            <button type=\"button\" data-load-attempts>Refresh attempts</button>\n          </div>\n          <form><fieldset><legend>Record an observed comparison</legend>\n          <label>Entry<select name=\"entry\"><option value=\"\">Unplanned observation</option><option value=\"plan\">Plan a comparison</option><option value=\"choose\" disabled hidden>Choose a missing report</option></select></label>\n          <div data-assigned hidden><strong data-assigned-source></strong> <span data-assigned-conditions translate=\"no\"></span></div>\n          <label>Plan name<input name=\"plan\" maxlength=\"180\" required pattern=\".*\\S.*\"></label>\n          <label>Object<input name=\"object\" required maxlength=\"180\" pattern=\".*\\S.*\"></label>\n          <label>Route<input name=\"route\" required maxlength=\"180\" pattern=\".*\\S.*\"></label>\n          <label>Finish condition<input name=\"finish\" required maxlength=\"180\" pattern=\".*\\S.*\"></label>\n          <p data-plan-hint>Separate references with commas. Leave unused sources blank.</p>\n          <label>Manual references<input name=\"manualRefs\"></label>\n          <label>Simpler platform references<input name=\"simplerRefs\"></label>\n          <label>Physical T1 references<input name=\"t1Refs\"></label>\n          <label>Source<select name=\"source\"><option value=\"Manual\">Manual</option><option value=\"Simpler platform\">Simpler platform</option><option value=\"Physical T1\">Physical T1</option></select></label>\n          <label>Outcome<select name=\"stage\"><option value=\"\">Completed</option><option value=\"pick\">Pick failed</option><option value=\"carry\">Carry interrupted</option><option value=\"place\">Place failed</option><option value=\"stop\">Stop failed</option><option value=\"unstarted\">Did not start</option></select></label>\n          <label>Active minutes<input name=\"minutes\" type=\"number\" min=\"0\" step=\"any\" required></label>\n          <label>Interventions<input name=\"interventions\" type=\"number\" min=\"0\" max=\"2147483647\" step=\"1\" required></label>\n          <label>Attempt reference<input name=\"reference\" required maxlength=\"180\" pattern=\".*\\S.*\"></label>\n          <button type=\"submit\">Add attempt</button>\n          <p data-effort>Include setup and recovery in active minutes. Compare attempts only under matching conditions.</p>\n          </fieldset></form>\n          <details data-plan-results hidden><summary>Comparison results</summary>\n            <div class=\"review-scroll\"><table><caption translate=\"no\"></caption>\n            <tbody data-plans></tbody></table></div>\n            <p>Minutes per completion include all attempts and require every report and at least one completion.</p>\n          </details>\n          <details data-attempts hidden><summary>Attempt reference</summary>\n            <div class=\"review-scroll\"><table><thead><tr><th>Attempt reference</th><th>Object</th><th>Route</th><th>Finish condition</th><th>Plan name</th><th>Source</th><th>Outcome</th><th>Active minutes</th><th>Interventions</th></tr></thead>\n            <tbody data-rows></tbody></table></div>\n          </details>\n          <details data-unplanned hidden><summary>Unplanned observations</summary>\n            <div class=\"review-scroll\"><table><thead><tr><th>Source</th><th>Completed / recorded</th><th>Active minutes</th><th>Interventions</th><th>Failures by stage</th></tr></thead>\n            <tbody data-workload></tbody></table></div>\n            <p>Missing measurements are shown as a dash.</p>\n          </details>\n          <details data-simulation><summary>Offline tabletop simulation</summary>\n            <p>Tabletop simulation. The same closing command tests two object positions. A stopped hand can still hold a load.</p>\n            <p data-result role=\"status\"></p>\n            <div class=\"review-scroll\"><table><thead><tr><th>Scenario</th><th>Object X (µm)</th><th>Lift (µm)</th><th>Final support</th><th>Outcome</th></tr></thead>\n            <tbody data-objects></tbody></table></div>\n            <div class=\"review-scroll\"><table><thead><tr><th>Source</th><th>Completed / recorded</th><th>Active minutes</th><th>Interventions</th><th>Failures by stage</th></tr></thead>\n            <tbody data-simulation-workload></tbody></table></div>\n            <p>Missing measurements are shown as a dash.</p>\n            <button type=\"button\" data-replay>Repeat simulation</button>\n          </details>\n          <button type=\"button\" data-export>Save handoff</button>\n        </details>\n        <details data-hold><summary>E1 · Hold attempt · 2026-11-23</summary>\n          <p>Archived records from separate runs</p>\n          <dl><dt>Receive-only shadow</dt><dd data-shadow></dd><dt>Supervised physical attempt</dt><dd data-trial></dd></dl>\n          <p data-boundary role=\"status\"></p>\n          <p>Owner · Controls. Reopen after offline review of the leg drift and handback evidence.</p>\n          <button type=\"button\" data-handoff disabled>Save handoff</button>\n        </details>\n      </div></section>",
      ),
    )
    |> ignore
    let el : V = v((name : V) => {
      call(slot, "querySelector", [combine(combine(v("[data-"), name), v("]"))])
    })
    let form : V = call(slot, "querySelector", [v("form")])
    let entry : V = call(prop(form, "elements"), "namedItem", [v("entry")])
    let picker : V = invoke(el, [v("active-plan")])
    let results : V = invoke(el, [v("plan-results")])
    let mut jobs : V = undef()
    let mut report : V = undef()
    let mut showing : V = v("")
    let group_23910 : V = comparison_form(
      form,
      view,
      v(() => invoke(render, [])),
      v(choose_plan),
    )
    let change_entry : V = prop(group_23910, "changeEntry")
    let update_form : V = prop(group_23910, "updateForm")
    fn controls() -> V {
      put(invoke(el, [v("book")]), "textContent", call(book, "message", []))
      |> ignore
      put(
        call(form, "querySelector", [v("fieldset")]),
        "disabled",
        fallback(prop(book, "busy"), () => {
          v(!truthy(v(!truthy(prop(book, "planDraft")))))
        }),
      )
      |> ignore
      put(
        picker,
        "disabled",
        fallback(prop(book, "busy"), () => {
          v(!truthy(v(!truthy(prop(book, "planDraft")))))
        }),
      )
      |> ignore
      for
        button in entries(
          call(invoke(el, [v("missing-refs")]), "querySelectorAll", [
            v("button"),
          ]),
        ) {
        put(
          button,
          "disabled",
          fallback(prop(book, "busy"), () => {
            v(!truthy(v(!truthy(prop(book, "planDraft")))))
          }),
        )
        |> ignore
      }
      put(
        invoke(el, [v("undo")]),
        "disabled",
        fallback(prop(book, "busy"), () => {
          v(
            !truthy(
              fallback(prop(book, "drafts"), () => prop(book, "planDraft")),
            ),
          )
        }),
      )
      |> ignore
      put(
        invoke(el, [v("save-attempts")]),
        "disabled",
        prop(invoke(el, [v("undo")]), "disabled"),
      )
      |> ignore
      call(prop(invoke(el, [v("job")]), "classList"), "toggle", [
        v("has-drafts"),
        v(
          !truthy(
            v(
              !truthy(
                fallback(prop(book, "drafts"), () => prop(book, "planDraft")),
              ),
            ),
          ),
        ),
      ])
      |> ignore
      put(
        invoke(el, [v("save-attempts")]),
        "textContent",
        if truthy(prop(book, "planDraft")) {
          v("Save plan to RoboBook")
        } else {
          v("Save attempts to RoboBook")
        },
      )
      |> ignore
      put(invoke(el, [v("load-attempts")]), "disabled", prop(book, "busy"))
      |> ignore
      undef()
    }
    fn show_coverage() -> V {
      let summary : V = saved_comparison(view)
      let active : V = then_value(v(same(opt(summary, "status"), v("ready"))), () => {
        optional_method(opt(report, "plans"), "find", [
          v((plan : V) => v(same(prop(plan, "name"), prop(summary, "name")))),
        ])
      })
      put(
        picker,
        "value",
        if truthy(active) {
          prop(active, "name")
        } else {
          v("")
        },
      )
      |> ignore
      put(
        invoke(el, [v("unavailable")]),
        "hidden",
        v(!same(opt(summary, "status"), v("missing"))),
      )
      |> ignore
      put(invoke(el, [v("coverage")]), "hidden", v(!truthy(active))) |> ignore
      call(invoke(el, [v("missing-refs")]), "replaceChildren", []) |> ignore
      put(results, "hidden", v(!truthy(active))) |> ignore
      if truthy(v(!truthy(active))) {
        return undef()
      }
      put(
        invoke(el, [v("saved-count")]),
        "textContent",
        combine(
          combine(prop(summary, "recorded"), v(" / ")),
          prop(summary, "scheduled"),
        ),
      )
      |> ignore
      put(invoke(el, [v("missing-label")]), "hidden", prop(summary, "complete"))
      |> ignore
      put(
        invoke(el, [v("missing-count")]),
        "textContent",
        prop(summary, "missing"),
      )
      |> ignore
      put(
        invoke(el, [v("complete")]),
        "hidden",
        v(!truthy(prop(summary, "complete"))),
      )
      |> ignore
      let saved : V = prop(book, "savedReferences")
      let missing : V = call(prop(active, "attempts"), "filter", [
        v((a : V) => v(!truthy(call(saved, "has", [prop(a, "reference")])))),
      ])
      let available : V = make(global_value("Set"), [prop(active, "missing")])
      let mut more : V = undef()
      for element_25554 in entries(call(missing, "entries", [])) {
        let group_25554 : V = element_25554
        let i : V = opt(group_25554, "0")
        let group_25558 : V = opt(group_25554, "1")
        let reference : V = prop(group_25558, "reference")
        let source : V = prop(group_25558, "source")
        if truthy(v(same(i, v(3)))) {
          ({
            more = call(doc, "createElement", [v("details")])
            more
          })
          |> ignore
          let label : V = call(doc, "createElement", [v("summary")])
          put(label, "textContent", v("More missing reports")) |> ignore
          call(more, "append", [label]) |> ignore
          call(invoke(el, [v("missing-refs")]), "append", [more]) |> ignore
        }
        let pending : V = v(!truthy(call(available, "has", [reference])))
        let item : V = call(doc, "createElement", [
          if truthy(pending) {
            v("span")
          } else {
            v("button")
          },
        ])
        let id : V = call(doc, "createElement", [v("span")])
        let label : V = call(doc, "createElement", [v("span")])
        call(id, "setAttribute", [v("translate"), v("no")]) |> ignore
        put(id, "textContent", reference) |> ignore
        put(
          label,
          "textContent",
          if truthy(pending) {
            v("Unsaved")
          } else {
            source
          },
        )
        |> ignore
        call(item, "append", [id, label]) |> ignore
        if truthy(v(!truthy(pending))) {
          put(item, "type", v("button")) |> ignore
          put(prop(item, "dataset"), "chooseRef", reference) |> ignore
          put(
            item,
            "onclick",
            v(() => {
              invoke(change_entry, [
                combine(v("ref:"), reference),
                v(() => {
                  call(
                    call(prop(form, "elements"), "namedItem", [v("stage")]),
                    "focus",
                    [],
                  )
                }),
              ])
            }),
          )
          |> ignore
        }
        let list : V = fallback(more, () => invoke(el, [v("missing-refs")]))
        call(list, "append", [item]) |> ignore
      }
      let result_view : V = combine(
        combine(prop(active, "name"), v("/")),
        prop(summary, "complete"),
      )
      if truthy(v(!same(showing, result_view))) {
        ({
          showing = result_view
          showing
        })
        |> ignore
        put(results, "open", prop(summary, "complete")) |> ignore
        if truthy(prop(summary, "complete")) {
          call(form, "before", [results]) |> ignore
        } else {
          call(form, "after", [results]) |> ignore
        }
      }
      render_plan(invoke(el, [v("plans")]), active) |> ignore
      undef()
    }
    put(
      picker,
      "onchange",
      v(() => {
        let next : V = prop(picker, "value")
        let missing : V = call(prop(report, "plans"), "some", [
          v((plan : V) => {
            then_value(v(same(prop(plan, "name"), next)), () => {
              prop(prop(plan, "missing"), "length")
            })
          }),
        ])
        put(picker, "value", prop(view, "active")) |> ignore
        invoke(change_entry, [
          if truthy(missing) {
            v("choose")
          } else {
            v("")
          },
          v(() => choose_plan(next)),
        ])
        |> ignore
        undef()
      }),
    )
    |> ignore
    render = v(() => {
      let observations : V = call(book, "rows", [])
      ({
        report = job_review(
          coalesce(jobs, () => sequence([])),
          observations,
          prop(book, "plans"),
        )
        report
      })
      |> ignore
      if truthy(prop(book, "planDraft")) {
        put(report, "draft_plan", prop(book, "planDraft")) |> ignore
      }
      if truthy(prop(book, "drafts")) {
        put(
          report,
          "draft_references",
          call(
            call(observations, "slice", [v(-number(prop(book, "drafts")))]),
            "map",
            [v((row : V) => prop(row, "reference"))],
          ),
        )
        |> ignore
      }
      put(
        invoke(el, [v("unplanned")]),
        "hidden",
        v(!truthy(prop(prop(report, "comparisons"), "length"))),
      )
      |> ignore
      render_workload(
        invoke(el, [v("workload")]),
        prop(report, "comparisons"),
        undef(),
      )
      |> ignore
      put(
        invoke(el, [v("planned")]),
        "hidden",
        v(!truthy(prop(prop(report, "plans"), "length"))),
      )
      |> ignore
      let first : V = call(doc, "createElement", [v("option")])
      put(first, "value", v("")) |> ignore
      put(first, "textContent", v("Choose a comparison")) |> ignore
      put(first, "disabled", v(true)) |> ignore
      call(picker, "replaceChildren", [first]) |> ignore
      for plan in entries(prop(report, "plans")) {
        let option : V = call(doc, "createElement", [v("option")])
        call(option, "setAttribute", [v("translate"), v("no")]) |> ignore
        put(option, "textContent", put(option, "value", prop(plan, "name")))
        |> ignore
        call(picker, "append", [option]) |> ignore
      }
      show_coverage() |> ignore
      if truthy(
          then_value(prop(view, "showMissing"), () => {
            v(!same(prop(view, "read"), v("idle")))
          }),
        ) {
        put(view, "showMissing", v(false)) |> ignore
        if truthy(
            then_value(
              then_value(v(!truthy(prop(view, "input"))), () => {
                v(!truthy(prop(book, "planDraft")))
              }),
              () => opt(saved_comparison(view), "missing"),
            ),
          ) {
          put(entry, "value", v("choose")) |> ignore
        }
      }
      invoke(update_form, [prop(report, "plans")]) |> ignore
      put(
        invoke(el, [v("attempts")]),
        "hidden",
        v(!truthy(prop(observations, "length"))),
      )
      |> ignore
      if truthy(prop(invoke(el, [v("attempts")]), "open")) {
        render_attempts(invoke(el, [v("rows")]), book) |> ignore
      }
      controls() |> ignore
      undef()
    })
    call(invoke(el, [v("attempts")]), "addEventListener", [
      v("toggle"),
      v(() => {
        if truthy(prop(invoke(el, [v("attempts")]), "open")) {
          render_attempts(invoke(el, [v("rows")]), book) |> ignore
        } else {
          call(invoke(el, [v("rows")]), "replaceChildren", []) |> ignore
        }
        undef()
      }),
    ])
    |> ignore
    open_value = v(() => {
      put(invoke(el, [v("job")]), "open", v(true)) |> ignore
      if truthy(v(same(prop(view, "read"), v("idle")))) {
        ({
          sync(undef()) |> ignore
          undef()
        })
        |> ignore
      }
      invoke(render, []) |> ignore
      if truthy(prop(view, "queued")) {
        put(view, "queued", v(false)) |> ignore
        call(
          call(invoke(el, [v("job")]), "querySelector", [v("summary")]),
          "focus",
          [],
        )
        |> ignore
      }
      undef()
    })
    call(invoke(el, [v("job")]), "addEventListener", [
      v("toggle"),
      v(() => {
        if truthy(
            then_value(
              then_value(v(!truthy(report)), () => {
                prop(invoke(el, [v("job")]), "open")
              }),
              () => v(same(book, prop(view, "book"))),
            ),
          ) {
          invoke(open_value, []) |> ignore
        }
        undef()
      }),
    ])
    |> ignore
    fn simulate() -> V {
      ({
        jobs = call(global_value("JSON"), "parse", [
          call(app, "simulateJobs", []),
        ])
        jobs
      })
      |> ignore
      invoke(render, []) |> ignore
      put(
        invoke(el, [v("result")]),
        "textContent",
        if truthy(prop(report, "passed")) {
          v("All three expected outcomes and stops reproduced.")
        } else {
          v("Unexpected outcome. Review the recorded steps.")
        },
      )
      |> ignore
      render_object_trace(
        invoke(el, [v("objects")]),
        call(prop(report, "attempts"), "slice", [v(0), prop(jobs, "length")]),
      )
      |> ignore
      render_workload(
        invoke(el, [v("simulation-workload")]),
        sequence([]),
        lookup(prop(report, "summary"), v("T1 simulation")),
      )
      |> ignore
      undef()
    }
    call(invoke(el, [v("simulation")]), "addEventListener", [
      v("toggle"),
      v(() => {
        if truthy(
            then_value(v(!truthy(jobs)), () => {
              prop(invoke(el, [v("simulation")]), "open")
            }),
          ) {
          simulate() |> ignore
        }
        undef()
      }),
    ])
    |> ignore
    put(invoke(el, [v("save-attempts")]), "onclick", v(() => sync(v(true))))
    |> ignore
    put(invoke(el, [v("load-attempts")]), "onclick", v(() => sync(v(false))))
    |> ignore
    put(invoke(el, [v("replay")]), "onclick", v(simulate)) |> ignore
    put(
      invoke(el, [v("export")]),
      "onclick",
      v(() => {
        if truthy(v(!truthy(jobs))) {
          simulate() |> ignore
        }
        invoke(prop(prop(api_bindings, "dependency_0"), "downloadEvidence"), [
          doc,
          v("t1-jobs.json"),
          report,
        ])
        |> ignore
        undef()
      }),
    )
    |> ignore
    put(
      invoke(el, [v("undo")]),
      "onclick",
      v(() => {
        call(book, "undo", []) |> ignore
        invoke(render, []) |> ignore
        undef()
      }),
    )
    |> ignore
    call(invoke(el, [v("hold")]), "addEventListener", [
      v("toggle"),
      v(() => {
        promise(() => {
          if truthy(
              @host.checked(() => {
                v(!truthy(prop(invoke(el, [v("hold")]), "open")))
              }),
            ) {
            return undef()
          }
          let attempted = wrap_async(() => {
            let group_29820 : V = wait(() => {
              invoke(prop(api_bindings, "load_0"), [])
            })
            let hold_review : V = prop(group_29820, "holdReview")
            let evidence : V = @host.checked(() => invoke(hold_review, []))
            @host.checked(() => {
              put(
                invoke(el, [v("shadow")]),
                "textContent",
                combine(prop(prop(evidence, "shadow"), "active_ms"), v(" ms")),
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                invoke(el, [v("trial")]),
                "textContent",
                combine(
                  combine(
                    combine(
                      prop(prop(evidence, "trial"), "wire_duration_ms"),
                      v(" / "),
                    ),
                    prop(prop(evidence, "trial"), "requested_active_ms"),
                  ),
                  v(" ms"),
                ),
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                invoke(el, [v("boundary")]),
                "textContent",
                if truthy(prop(evidence, "reproduced")) {
                  v(
                    "Shadow passed. The physical trial stopped on leg drift. Takeover remains unqualified.",
                  )
                } else {
                  v("Archive changed. Review the original evidence.")
                },
              )
            })
            |> ignore
            @host.checked(() => {
              put(invoke(el, [v("handoff")]), "disabled", v(false))
            })
            |> ignore
            @host.checked(() => {
              put(
                invoke(el, [v("handoff")]),
                "onclick",
                v(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_0"), "downloadEvidence"),
                    [doc, v("e1-hold-review.json"), evidence],
                  )
                }),
              )
            })
            |> ignore
            fallthrough
          })
          match attempted {
            Ok(value) => if !same(value, fallthrough) { return value }
            Err(thrown) => {
              ignore(thrown)
              @host.checked(() => {
                put(
                  invoke(el, [v("boundary")]),
                  "textContent",
                  v("Archive unavailable."),
                )
              })
              |> ignore
            }
          }
          undef()
        })
      }),
    ])
    |> ignore
    ({
      current = obj([
        ("slot", slot),
        ("open", open_value),
        (
          "opened",
          v(() => {
            then_value(prop(slot, "isConnected"), () => {
              prop(invoke(el, [v("job")]), "open")
            })
          }),
        ),
        ("showCoverage", v(show_coverage)),
        ("render", render),
        ("controls", v(controls)),
      ])
      current
    })
    |> ignore
    if truthy(prop(view, "queued")) {
      invoke(open_value, []) |> ignore
    }
    undef()
  })
  return obj([
    ("attach", attach),
    ("mount", mount),
    ("restore", v(restore)),
    ("openPlan", v(open_plan)),
    ("reset", v(reset)),
    ("hasDraft", v(has_draft)),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  outcomes.val = obj([
    ("", v("Completed")),
    ("pick", v("Pick failed")),
    ("carry", v("Carry interrupted")),
    ("place", v("Place failed")),
    ("stop", v("Stop failed")),
    ("unstarted", v("Did not start")),
    ("unknown", v("Object unobserved")),
  ])
  stages.val = merge([
    obj([]),
    outcomes.val,
    obj([
      ("pick", v("Pick")),
      ("carry", v("Carry")),
      ("place", v("Place")),
      ("stop", v("Stop")),
    ]),
  ])
  reference_fields.val = sequence([
    v("manualRefs"),
    v("simplerRefs"),
    v("t1Refs"),
  ])
  obj([
    ("jobSummary", v(job_summary)),
    ("jobReview", v(job_review)),
    ("reviewPanels", v(review_panels)),
  ])
}
