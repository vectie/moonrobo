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
  sequence,
  entries,
  spread,
  fallback,
  default_value,
  wait,
  promise,
  scalar,
  throw_value,
}

///|
let f : Ref[V] = Ref(undef())

///|
let fl : Ref[V] = Ref(undef())

///|
let bits : Ref[V] = Ref(undef())

///|
fn bf16(x : V) -> V {
  put(fl.val, string(v(0)), x) |> ignore
  let u : V = lookup(bits.val, v(0))
  put(
    bits.val,
    string(v(0)),
    v(
      number(
        combine(
          combine(u, v(32767)),
          v(
            number(
              v(
                (number(u).to_int().reinterpret_as_uint() >>
                number(v(16)).to_int()).to_double(),
              ),
            ).to_int() &
            number(v(1)).to_int(),
          ),
        ),
      ).to_int() &
      number(v(4294901760.0)).to_int(),
    ),
  )
  |> ignore
  return lookup(fl.val, v(0))
}

///|
let vec : Ref[V] = Ref(undef())

///|
let mv : Ref[V] = Ref(undef())

///|
let tr : Ref[V] = Ref(undef())

///|
let mm : Ref[V] = Ref(undef())

///|
let six : Ref[V] = Ref(undef())

///|
fn heading(r : V) -> V {
  let left : V = v(
    number(
      combine(
        call(global_value("Math"), "pow", [lookup(r, v(4)), v(2)]),
        call(global_value("Math"), "pow", [lookup(r, v(1)), v(2)]),
      ),
    ) >
    number(
      combine(
        call(global_value("Math"), "pow", [lookup(r, v(0)), v(2)]),
        call(global_value("Math"), "pow", [lookup(r, v(3)), v(2)]),
      ),
    ),
  )
  let x : V = if truthy(left) { lookup(r, v(4)) } else { lookup(r, v(0)) }
  let y : V = if truthy(left) {
    v(-number(lookup(r, v(1))))
  } else {
    lookup(r, v(3))
  }
  let n : V = call(global_value("Math"), "max", [
    call(global_value("Math"), "hypot", [x, y]),
    v(1.0e-12),
  ])
  return sequence([
    v(number(x) / number(n)),
    v(-number(y) / number(n)),
    v(0),
    v(number(y) / number(n)),
    v(number(x) / number(n)),
    v(0),
    v(0),
    v(0),
    v(1),
  ])
}

///|
fn frame(row : V) -> V {
  return obj([
    ("p", call(row, "slice", [v(0), v(3)])),
    ("r", call(row, "slice", [v(3), v(12)])),
    ("v", call(row, "slice", [v(12), v(15)])),
    ("w", call(row, "slice", [v(15), v(18)])),
    ("q", call(row, "slice", [v(18), v(47)])),
    ("qd", call(row, "slice", [v(47), v(76)])),
  ])
}

///|
let flatten : Ref[V] = Ref(undef())

///|
fn observation(s : V, prev : V, ref_value : V, defaults : V) -> V {
  return sequence(
    spread([
      v(
        call(global_value("Array"), "from", [
          invoke(vec.val, [prop(s, "q"), defaults, v(-1.0)]),
        ]),
      ),
      v(call(global_value("Array"), "from", [prop(s, "qd")])),
      v(
        call(global_value("Array"), "from", [
          invoke(mv.val, [invoke(tr.val, [prop(s, "r")]), prop(s, "w")]),
        ]),
      ),
      sequence([v(-number(lookup(prop(s, "r"), v(6))))]),
      sequence([v(-number(lookup(prop(s, "r"), v(7))))]),
      sequence([v(-number(lookup(prop(s, "r"), v(8))))]),
      v(call(global_value("Array"), "from", [prev])),
      v(
        call(global_value("Array"), "from", [
          invoke(six.val, [
            invoke(mm.val, [
              invoke(tr.val, [prop(s, "r")]),
              prop(ref_value, "r"),
            ]),
          ]),
        ]),
      ),
    ]).cast(),
  )
}

///|
fn goal(clip : V, i : V) -> V {
  let now : V = lookup(clip, i)
  let ht : V = invoke(tr.val, [heading(prop(now, "r"))])
  let out_value : V = sequence([])
  for k = v(1); truthy(v(number(k) <= 10.0)); k = v(number(k) + 1.0) {
    let s : V = lookup(
      clip,
      call(global_value("Math"), "min", [
        combine(i, k),
        v(scalar(clip, "length") - 1.0),
      ]),
    )
    let rt : V = invoke(tr.val, [prop(s, "r")])
    call(
      out_value,
      "push",
      spread([
        v(
          call(global_value("Array"), "from", [
            invoke(mv.val, [
              ht,
              invoke(vec.val, [prop(s, "p"), prop(now, "p"), v(-1.0)]),
            ]),
          ]),
        ),
        v(
          call(global_value("Array"), "from", [
            invoke(six.val, [invoke(mm.val, [ht, prop(s, "r")])]),
          ]),
        ),
        v(
          call(global_value("Array"), "from", [
            invoke(mv.val, [rt, prop(s, "v")]),
          ]),
        ),
        v(
          call(global_value("Array"), "from", [
            invoke(mv.val, [rt, prop(s, "w")]),
          ]),
        ),
        v(call(global_value("Array"), "from", [prop(s, "q")])),
        v(
          call(global_value("Array"), "from", [
            call(prop(s, "qd"), "map", [
              v((v_value : V) => v(number(v_value) * 0.1)),
            ]),
          ]),
        ),
      ]).cast(),
    )
    |> ignore
  }
  return out_value
}

///|
fn world_input(s : V, a : V, friction : V) -> V {
  let rt : V = invoke(tr.val, [prop(s, "r")])
  return sequence(
    spread([
      sequence([lookup(prop(s, "p"), v(2))]),
      v(
        call(global_value("Array"), "from", [
          invoke(six.val, [
            invoke(mm.val, [
              invoke(tr.val, [heading(prop(s, "r"))]),
              prop(s, "r"),
            ]),
          ]),
        ]),
      ),
      v(
        call(global_value("Array"), "from", [invoke(mv.val, [rt, prop(s, "v")])]),
      ),
      v(
        call(global_value("Array"), "from", [invoke(mv.val, [rt, prop(s, "w")])]),
      ),
      v(call(global_value("Array"), "from", [prop(s, "q")])),
      v(call(global_value("Array"), "from", [prop(s, "qd")])),
      v(call(global_value("Array"), "from", [a])),
      sequence([v((number(friction) - 0.75) / 0.45)]),
      v(
        call(global_value("Array"), "from", [
          call(invoke(global_value("Array"), [v(32)]), "fill", [v(0)]),
        ]),
      ),
    ]).cast(),
  )
}

///|
fn integrate(s : V, d : V) -> V {
  let group_2316 : V = call(d, "slice", [v(3), v(6)])
  let x : V = opt(group_2316, "0")
  let y : V = opt(group_2316, "1")
  let z : V = opt(group_2316, "2")
  let t : V = call(global_value("Math"), "hypot", [x, y, z])
  let a : V = if truthy(v(number(t) < 0.000001)) {
    v(1.0 - number(t) * number(t) / 6.0)
  } else {
    v(number(call(global_value("Math"), "sin", [t])) / number(t))
  }
  let b : V = if truthy(v(number(t) < 0.000001)) {
    v(0.5 - number(t) * number(t) / 24.0)
  } else {
    v(
      (1.0 - number(call(global_value("Math"), "cos", [t]))) /
      (number(t) * number(t)),
    )
  }
  let k : V = sequence([
    v(0),
    v(-number(z)),
    y,
    z,
    v(0),
    v(-number(x)),
    v(-number(y)),
    x,
    v(0),
  ])
  let k_k2 : V = invoke(mm.val, [k, k])
  let rot : V = call(k, "map", [
    v((v_value : V, i : V) => {
      combine(
        combine(
          if truthy(v(same(v(number(i).mod(4.0)), v(0)))) {
            v(1)
          } else {
            v(0)
          },
          v(number(a) * number(v_value)),
        ),
        v(number(b) * number(lookup(k_k2, i))),
      )
    }),
  ])
  return obj([
    (
      "p",
      invoke(vec.val, [
        prop(s, "p"),
        invoke(mv.val, [heading(prop(s, "r")), call(d, "slice", [v(0), v(3)])]),
      ]),
    ),
    ("r", invoke(mm.val, [prop(s, "r"), rot])),
    (
      "v",
      invoke(vec.val, [
        prop(s, "v"),
        invoke(mv.val, [prop(s, "r"), call(d, "slice", [v(6), v(9)])]),
      ]),
    ),
    (
      "w",
      invoke(vec.val, [
        prop(s, "w"),
        invoke(mv.val, [prop(s, "r"), call(d, "slice", [v(9), v(12)])]),
      ]),
    ),
    ("q", invoke(vec.val, [prop(s, "q"), call(d, "slice", [v(12), v(41)])])),
    ("qd", invoke(vec.val, [prop(s, "qd"), call(d, "slice", [v(41)])])),
  ])
}

///|
fn digest(buffer : V) -> V {
  promise(() => {
    return call(
      call(global_value("Array"), "from", [
        make(global_value("Uint8Array"), [
          wait(() => {
            call(prop(global_value("crypto"), "subtle"), "digest", [
              v("SHA-256"),
              buffer,
            ])
          }),
        ]),
        v((v_value : V) => {
          call(call(v_value, "toString", [v(16)]), "padStart", [v(2), v("0")])
        }),
      ]),
      "join",
      [v("")],
    )
  })
}

///|
fn model_from_bytes(meta : V, buffer : V, kernel : V) -> V {
  promise(() => {
    if truthy(
        {
          let condition = fallback(
            fallback(
              fallback(
                fallback(
                  v(!same(prop(meta, "format"), v("moonrobo.browser-g1.v1"))),
                  () => {
                    v(
                      !same(
                        prop(prop(meta, "contract"), "observation_dim"),
                        v(99),
                      ),
                    )
                  },
                ),
                () => {
                  v(
                    !same(prop(prop(meta, "contract"), "history_frames"), v(10)),
                  )
                },
              ),
              () => {
                v(
                  !same(
                    prop(prop(prop(meta, "contract"), "joints"), "length"),
                    v(29),
                  ),
                )
              },
            ),
            () => {
              v(
                !same(
                  prop(buffer, "byteLength"),
                  v(number(prop(meta, "floats")) * 4.0),
                ),
              )
            },
          )
          if truthy(condition) {
            condition
          } else {
            v(!same(wait(() => digest(buffer)), prop(meta, "sha256")))
          }
        },
      ) {
      return @host.reject(
        invoke(global_value("Error"), [v("Model or checkpoint digest mismatch")]),
      )
    }
    let space : V = v(2048)
    let mem : V = @host.checked(() => {
      make(prop(global_value("WebAssembly"), "Memory"), [
        obj([
          (
            "initial",
            call(global_value("Math"), "ceil", [
              v(
                number(
                  combine(prop(buffer, "byteLength"), v(number(space) * 8.0)),
                ) /
                65536.0,
              ),
            ]),
          ),
        ]),
      ])
    })
    let heap : V = @host.checked(() => {
      make(global_value("Float32Array"), [prop(mem, "buffer")])
    })
    @host.checked(() => {
      call(heap, "set", [make(global_value("Float32Array"), [buffer])])
    })
    |> ignore
    let group_3665 : V = wait(() => {
      call(global_value("WebAssembly"), "instantiate", [
        kernel,
        obj([("model", obj([("memory", mem)]))]),
      ])
    })
    let group_3680 : V = prop(group_3665, "exports")
    let linear : V = prop(group_3680, "linear")
    for
      net in entries(
        call(global_value("Object"), "values", [prop(meta, "networks")]),
      ) {
      for l in entries(net) {
        let end : V = combine(
          prop(l, "start"),
          v(number(combine(prop(l, "input"), v(1))) * number(prop(l, "output"))),
        )
        if truthy(
            @host.checked(() => {
              fallback(
                fallback(
                  fallback(
                    fallback(
                      fallback(
                        fallback(
                          v(
                            !truthy(
                              call(global_value("Number"), "isInteger", [
                                prop(l, "start"),
                              ]),
                            ),
                          ),
                          () => v(number(prop(l, "start")) < 0.0),
                        ),
                        () => v(number(prop(l, "input")) > number(space)),
                      ),
                      () => v(number(prop(l, "output")) > number(space)),
                    ),
                    () => v(number(prop(l, "output")) < 1.0),
                  ),
                  () => v(number(prop(l, "input")) < 1.0),
                ),
                () => {
                  v(
                    number(
                      combine(
                        end,
                        if truthy(prop(l, "layerNorm")) {
                          v(2.0 * number(prop(l, "output")))
                        } else {
                          v(0)
                        },
                      ),
                    ) >
                    number(prop(meta, "floats")),
                  )
                },
              )
            }),
          ) {
          return @host.reject(
            invoke(global_value("Error"), [v("Invalid tensor layout")]),
          )
        }
        for i = prop(l, "start")
            truthy(v(number(i) < number(end)))
            i = v(number(i) + 1.0) {
          @host.checked(() => put(heap, string(i), bf16(lookup(heap, i))))
          |> ignore
        }
      }
    }
    fn run(net : V, input : V) -> V {
      let mut src : V = prop(meta, "floats")
      let mut dst : V = combine(src, space)
      if truthy(
          v(!same(prop(input, "length"), prop(lookup(net, v(0)), "input"))),
        ) {
        return throw_value(
          invoke(global_value("Error"), [v("Wrong network input width")]),
        )
      }
      for i = v(0)
          truthy(v(number(i) < scalar(input, "length")))
          i = v(number(i) + 1.0) {
        put(heap, string(combine(src, i)), bf16(lookup(input, i))) |> ignore
      }
      for n = v(0)
          truthy(v(number(n) < scalar(net, "length")))
          n = v(number(n) + 1.0) {
        let l : V = lookup(net, n)
        let b : V = combine(
          prop(l, "start"),
          v(number(prop(l, "input")) * number(prop(l, "output"))),
        )
        invoke(linear, [
          v(4.0 * number(prop(l, "start"))),
          v(4.0 * number(b)),
          v(4.0 * number(src)),
          v(4.0 * number(dst)),
          v(number(prop(l, "input")) * 4.0),
          prop(l, "output"),
        ])
        |> ignore
        let out_value : V = call(heap, "subarray", [
          dst,
          combine(dst, prop(l, "output")),
        ])
        for j = v(0)
            truthy(v(number(j) < scalar(out_value, "length")))
            j = v(number(j) + 1.0) {
          put(out_value, string(j), bf16(lookup(out_value, j))) |> ignore
        }
        if truthy(prop(l, "layerNorm")) {
          let mut sum : V = v(0)
          let mut varsum : V = v(0)
          for v_value in entries(out_value) {
            ({
              sum = combine(sum, v_value)
              sum
            })
            |> ignore
          }
          let mean : V = v(number(sum) / scalar(out_value, "length"))
          for v_value in entries(out_value) {
            ({
              varsum = combine(
                varsum,
                call(global_value("Math"), "pow", [
                  v(number(v_value) - number(mean)),
                  v(2),
                ]),
              )
              varsum
            })
            |> ignore
          }
          let inv : V = v(
            1.0 /
            number(
              call(global_value("Math"), "sqrt", [
                combine(
                  v(number(varsum) / scalar(out_value, "length")),
                  v(0.00001),
                ),
              ]),
            ),
          )
          for j = v(0)
              truthy(v(number(j) < scalar(out_value, "length")))
              j = v(number(j) + 1.0) {
            let x : V = invoke(f.val, [
              combine(
                v(
                  (number(lookup(out_value, j)) - number(mean)) *
                  number(inv) *
                  number(
                    lookup(heap, combine(combine(b, prop(l, "output")), j)),
                  ),
                ),
                lookup(
                  heap,
                  combine(combine(b, v(2.0 * number(prop(l, "output")))), j),
                ),
              ),
            ])
            put(
              out_value,
              string(j),
              bf16(
                v(
                  number(x) /
                  number(
                    combine(
                      v(1),
                      call(global_value("Math"), "exp", [v(-number(x))]),
                    ),
                  ),
                ),
              ),
            )
            |> ignore
          }
        } else if truthy(v(number(n) < scalar(net, "length") - 1.0)) {
          for j = v(0)
              truthy(v(number(j) < scalar(out_value, "length")))
              j = v(number(j) + 1.0) {
            let x : V = lookup(out_value, j)
            put(
              out_value,
              string(j),
              bf16(
                if truthy(v(number(x) < 0.0)) {
                  call(global_value("Math"), "expm1", [x])
                } else {
                  x
                },
              ),
            )
            |> ignore
          }
        }
        ({
          let assigned = sequence([dst, src])
          ({
            src = prop(assigned, "0")
            src
          })
          |> ignore
          ({
            dst = prop(assigned, "1")
            dst
          })
          |> ignore
          assigned
        })
        |> ignore
      }
      return call(global_value("Array"), "from", [
        call(heap, "subarray", [
          src,
          combine(src, prop(call(net, "at", [v(-1.0)]), "output")),
        ]),
      ])
    }
    let norms : V = @host.checked(() => {
      call(prop(meta, "normalizers"), "map", [
        v((n : V, i : V) => {
          obj([
            ("mean", prop(n, "mean")),
            (
              "std",
              call(prop(n, "variance"), "map", [
                v((v_value : V) => {
                  invoke(f.val, [
                    call(global_value("Math"), "sqrt", [
                      invoke(f.val, [
                        combine(
                          v_value,
                          if truthy(v(same(i, v(1)))) {
                            v(1.0e-8)
                          } else {
                            v(0.0001)
                          },
                        ),
                      ]),
                    ]),
                  ])
                }),
              ]),
            ),
          ])
        }),
      ])
    })
    let norm : V = v((v_value : V, i : V) => {
      let n : V = lookup(norms, i)
      return call(v_value, "map", [
        v((x : V, j : V) => {
          invoke(f.val, [
            v(
              number(
                invoke(f.val, [
                  v(
                    number(invoke(f.val, [x])) -
                    number(lookup(prop(n, "mean"), j)),
                  ),
                ]),
              ) /
              number(lookup(prop(n, "std"), j)),
            ),
          ])
        }),
      ])
    })
    return @host.checked(() => {
      obj([
        ("meta", meta),
        (
          "action",
          v((history : V, g : V) => {
            let z : V = call(
              run(
                prop(prop(meta, "networks"), "encoder"),
                invoke(norm, [g, v(3)]),
              ),
              "map",
              [
                v((x : V) => {
                  invoke(f.val, [call(global_value("Math"), "tanh", [x])])
                }),
              ],
            )
            return run(
              prop(prop(meta, "networks"), "decoder"),
              sequence(
                spread([
                  v(call(global_value("Array"), "from", [z])),
                  v(
                    call(global_value("Array"), "from", [
                      call(history, "flatMap", [
                        v((x : V) => invoke(norm, [x, v(2)])),
                      ]),
                    ]),
                  ),
                ]).cast(),
              ),
            )
          }),
        ),
        (
          "delta",
          v((input : V) => {
            let n : V = lookup(norms, v(1))
            return call(
              run(
                prop(prop(meta, "networks"), "world"),
                invoke(norm, [input, v(0)]),
              ),
              "map",
              [
                v((v_value : V, j : V) => {
                  invoke(f.val, [
                    combine(
                      invoke(f.val, [
                        v(number(v_value) * number(lookup(prop(n, "std"), j))),
                      ]),
                      lookup(prop(n, "mean"), j),
                    ),
                  ])
                }),
              ],
            )
          }),
        ),
      ])
    })
  })
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  f.val = prop(global_value("Math"), "fround")
  fl.val = make(global_value("Float32Array"), [v(1)])
  bits.val = make(global_value("Uint32Array"), [prop(fl.val, "buffer")])
  vec.val = v((a : V, b : V, arg_2 : V) => {
    let sgn : V = default_value(arg_2, () => v(1))
    call(a, "map", [
      v((v_value : V, i : V) => {
        combine(v_value, v(number(sgn) * number(lookup(b, i))))
      }),
    ])
  })
  mv.val = v((r : V, x : V) => {
    call(sequence([v(0), v(3), v(6)]), "map", [
      v((i : V) => {
        combine(
          combine(
            v(number(lookup(r, i)) * number(lookup(x, v(0)))),
            v(number(lookup(r, combine(i, v(1)))) * number(lookup(x, v(1)))),
          ),
          v(number(lookup(r, combine(i, v(2)))) * number(lookup(x, v(2)))),
        )
      }),
    ])
  })
  tr.val = v((r : V) => {
    sequence([
      lookup(r, v(0)),
      lookup(r, v(3)),
      lookup(r, v(6)),
      lookup(r, v(1)),
      lookup(r, v(4)),
      lookup(r, v(7)),
      lookup(r, v(2)),
      lookup(r, v(5)),
      lookup(r, v(8)),
    ])
  })
  mm.val = v((a : V, b : V) => {
    call(sequence([v(0), v(3), v(6)]), "flatMap", [
      v((i : V) => {
        call(sequence([v(0), v(1), v(2)]), "map", [
          v((j : V) => {
            combine(
              combine(
                v(number(lookup(a, i)) * number(lookup(b, j))),
                v(
                  number(lookup(a, combine(i, v(1)))) *
                  number(lookup(b, combine(j, v(3)))),
                ),
              ),
              v(
                number(lookup(a, combine(i, v(2)))) *
                number(lookup(b, combine(j, v(6)))),
              ),
            )
          }),
        ])
      }),
    ])
  })
  six.val = v((r : V) => {
    sequence([
      lookup(r, v(0)),
      lookup(r, v(1)),
      lookup(r, v(3)),
      lookup(r, v(4)),
      lookup(r, v(6)),
      lookup(r, v(7)),
    ])
  })
  flatten.val = v((s : V) => {
    sequence(
      spread([
        v(call(global_value("Array"), "from", [prop(s, "p")])),
        v(call(global_value("Array"), "from", [prop(s, "r")])),
        v(call(global_value("Array"), "from", [prop(s, "v")])),
        v(call(global_value("Array"), "from", [prop(s, "w")])),
        v(call(global_value("Array"), "from", [prop(s, "q")])),
        v(call(global_value("Array"), "from", [prop(s, "qd")])),
      ]).cast(),
    )
  })
  obj([
    ("bf16", v(bf16)),
    ("vec", vec.val),
    ("mv", mv.val),
    ("tr", tr.val),
    ("mm", mm.val),
    ("frame", v(frame)),
    ("flatten", flatten.val),
    ("observation", v(observation)),
    ("goal", v(goal)),
    ("worldInput", v(world_input)),
    ("integrate", v(integrate)),
    ("digest", v(digest)),
    ("modelFromBytes", v(model_from_bytes)),
  ])
}
