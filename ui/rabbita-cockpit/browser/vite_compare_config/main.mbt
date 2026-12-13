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
  then_value,
}

///|
let api_bindings : V = obj([])

///|
let public_dir : Ref[V] = Ref(undef())

///|
let read : Ref[V] = Ref(undef())

///|
let manifest : Ref[V] = Ref(undef())

///|
let sha : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  public_dir.val = make(global_value("URL"), [
    v("./public/"),
    prop(prop(api_bindings, "meta"), "url"),
  ])
  read.val = v((path : V) => {
    invoke(prop(prop(api_bindings, "dependency_1"), "readFileSync"), [
      make(global_value("URL"), [path, public_dir.val]),
    ])
  })
  manifest.val = v((path : V) => {
    call(global_value("JSON"), "parse", [invoke(read.val, [path])])
  })
  sha.val = v((data : V) => {
    call(
      call(
        invoke(prop(prop(api_bindings, "dependency_2"), "createHash"), [
          v("sha256"),
        ]),
        "update",
        [data],
      ),
      "digest",
      [v("hex")],
    )
  })
  obj([
    (
      "default",
      invoke(prop(prop(api_bindings, "dependency_0"), "defineConfig"), [
        obj([
          ("base", v("/robo/")),
          ("publicDir", v(false)),
          (
            "build",
            obj([
              (
                "rollupOptions",
                obj([
                  (
                    "input",
                    sequence([
                      v("compare.html"),
                      v("workflow.html"),
                      v("orientation.html"),
                      v("arm-ik.html"),
                    ]),
                  ),
                ]),
              ),
            ]),
          ),
          (
            "plugins",
            sequence([
              invoke(
                prop(prop(api_bindings, "dependency_3"), "orientationEvidence"),
                [],
              ),
              obj([
                ("name", v("public-compare")),
                (
                  "transformIndexHtml",
                  obj([
                    ("order", v("pre")),
                    (
                      "handler",
                      v((html : V) => {
                        return call(
                          call(
                            call(
                              call(html, "replaceAll", [
                                v("href=\"./compare.html\""),
                                v("href=\"./\""),
                              ]),
                              "replace",
                              [
                                v("class=\"brand\" href=\"./g1.html\""),
                                v("class=\"brand\" href=\"./\""),
                              ],
                            ),
                            "replace",
                            [
                              v("href=\"./g1.html\">G1"),
                              v("href=\"#g1-title\">G1"),
                            ],
                          ),
                          "replace",
                          [
                            v("href=\"./e1.html\">E1"),
                            v("href=\"#e1-title\">E1"),
                          ],
                        )
                      }),
                    ),
                  ]),
                ),
                (
                  "generateBundle",
                  obj([
                    ("order", v("post")),
                    (
                      "handler",
                      invoke(v(@host.bound_method), [
                        v((receiver : V, __value : V, bundle : V) => {
                          let page : V = lookup(bundle, v("compare.html"))
                          if truthy(v(!truthy(page))) {
                            call(receiver, "error", [
                              v("Missing comparison entry page"),
                            ])
                            |> ignore
                          }
                          call(global_value("Reflect"), "deleteProperty", [
                            bundle,
                            v(string(v("compare.html"))),
                          ])
                          |> ignore
                          put(page, "fileName", v("index.html")) |> ignore
                          put(bundle, string(prop(page, "fileName")), page)
                          |> ignore
                          let emit : V = v((path : V, data : V) => {
                            call(receiver, "emitFile", [
                              obj([
                                ("type", v("asset")),
                                ("fileName", path),
                                ("source", data),
                              ]),
                            ])
                          })
                          let copy : V = v((path : V, digest : V) => {
                            let data : V = invoke(read.val, [path])
                            if truthy(
                                then_value(digest, () => {
                                  v(!same(invoke(sha.val, [data]), digest))
                                }),
                              ) {
                              call(receiver, "error", [
                                combine(v("Digest mismatch: "), path),
                              ])
                              |> ignore
                            }
                            invoke(emit, [path, data]) |> ignore
                            undef()
                          })
                          let panel : V = invoke(manifest.val, [
                            v("heldout/tracks/manifest.json"),
                          ])
                          invoke(copy, [v("heldout/tracks/manifest.json")])
                          |> ignore
                          if truthy(
                              v(
                                !same(
                                  prop(prop(panel, "clips"), "length"),
                                  v(40),
                                ),
                              ),
                            ) {
                            call(receiver, "error", [
                              v("Expected 40 motion pairs"),
                            ])
                            |> ignore
                          }
                          let workflow : V = invoke(manifest.val, [
                            v("heldout/workflow/manifest.json"),
                          ])
                          if truthy(
                              fallback(
                                v(
                                  !same(
                                    prop(workflow, "panel_sha256"),
                                    prop(panel, "panel_sha256"),
                                  ),
                                ),
                                () => {
                                  v(
                                    !same(
                                      prop(prop(workflow, "clips"), "length"),
                                      prop(prop(panel, "clips"), "length"),
                                    ),
                                  )
                                },
                              ),
                            ) {
                            call(receiver, "error", [
                              v("Workflow and replay panels differ"),
                            ])
                            |> ignore
                          }
                          invoke(copy, [v("heldout/workflow/manifest.json")])
                          |> ignore
                          let orientation : V = invoke(manifest.val, [
                            v("heldout/orientation/manifest.json"),
                          ])
                          invoke(copy, [v("heldout/orientation/manifest.json")])
                          |> ignore
                          invoke(copy, [v("heldout/orientation/controls.json")])
                          |> ignore
                          invoke(copy, [
                            v("heldout/orientation/source-controls.json"),
                          ])
                          |> ignore
                          let arm_study : V = invoke(manifest.val, [
                            v("heldout/arm-ik/results.json"),
                          ])
                          if truthy(
                              fallback(
                                fallback(
                                  fallback(
                                    v(
                                      !same(
                                        prop(arm_study, "panel_sha256"),
                                        prop(panel, "panel_sha256"),
                                      ),
                                    ),
                                    () => {
                                      v(
                                        !same(
                                          prop(
                                            prop(arm_study, "clips"),
                                            "length",
                                          ),
                                          v(40),
                                        ),
                                      )
                                    },
                                  ),
                                  () => {
                                    v(
                                      !same(
                                        prop(
                                          arm_study, "source_orientation_manifest_sha256",
                                        ),
                                        invoke(sha.val, [
                                          invoke(read.val, [
                                            v(
                                              "heldout/orientation/manifest.json",
                                            ),
                                          ]),
                                        ]),
                                      ),
                                    )
                                  },
                                ),
                                () => {
                                  call(prop(arm_study, "clips"), "some", [
                                    v((c : V, i : V) => {
                                      fallback(
                                        fallback(
                                          fallback(
                                            v(
                                              !same(
                                                prop(c, "id"),
                                                prop(
                                                  lookup(
                                                    prop(panel, "clips"),
                                                    i,
                                                  ),
                                                  "id",
                                                ),
                                              ),
                                            ),
                                            () => {
                                              v(
                                                !same(
                                                  prop(c, "expected_steps"),
                                                  prop(
                                                    lookup(
                                                      prop(panel, "clips"),
                                                      i,
                                                    ),
                                                    "expected_steps",
                                                  ),
                                                ),
                                              )
                                            },
                                          ),
                                          () => {
                                            v(
                                              !same(
                                                prop(
                                                  lookup(
                                                    prop(c, "variants"),
                                                    v(0),
                                                  ),
                                                  "physical_sha256",
                                                ),
                                                prop(
                                                  prop(
                                                    lookup(
                                                      prop(panel, "clips"),
                                                      i,
                                                    ),
                                                    "e1",
                                                  ),
                                                  "sha256",
                                                ),
                                              ),
                                            )
                                          },
                                        ),
                                        () => {
                                          v(
                                            !same(
                                              prop(
                                                lookup(
                                                  prop(c, "variants"),
                                                  v(0),
                                                ),
                                                "normalized_return",
                                              ),
                                              prop(
                                                prop(
                                                  lookup(
                                                    prop(panel, "clips"),
                                                    i,
                                                  ),
                                                  "e1",
                                                ),
                                                "score",
                                              ),
                                            ),
                                          )
                                        },
                                      )
                                    }),
                                  ])
                                },
                              ),
                            ) {
                            call(receiver, "error", [
                              v(
                                "Arm retargeting study differs from the frozen panel",
                              ),
                            ])
                            |> ignore
                          }
                          invoke(copy, [v("heldout/arm-ik/results.json")])
                          |> ignore
                          let pair_audit : V = invoke(manifest.val, [
                            v("heldout/arm-ik/pair-audit.json"),
                          ])
                          let audited : V = call(
                            prop(arm_study, "clips"),
                            "find",
                            [
                              v((c : V) => {
                                v(
                                  same(
                                    prop(c, "id"),
                                    prop(pair_audit, "motion"),
                                  ),
                                )
                              }),
                            ],
                          )
                          if truthy(
                              fallback(
                                fallback(
                                  v(
                                    !truthy(
                                      opt(
                                        opt(audited, "pair_contact_traces"),
                                        "length",
                                      ),
                                    ),
                                  ),
                                  () => {
                                    v(
                                      !same(
                                        prop(pair_audit, "panel_sha256"),
                                        prop(panel, "panel_sha256"),
                                      ),
                                    )
                                  },
                                ),
                                () => {
                                  v(
                                    !same(
                                      prop(pair_audit, "scene_sha256"),
                                      prop(
                                        prop(prop(panel, "robots"), "e1"),
                                        "scene_sha256",
                                      ),
                                    ),
                                  )
                                },
                              ),
                            ) {
                            call(receiver, "error", [
                              v(
                                "Independent contact audit uses a different panel or scene",
                              ),
                            ])
                            |> ignore
                          }
                          for t in entries(prop(audited, "pair_contact_traces")) {
                            let other : V = lookup(
                              prop(pair_audit, "checks"),
                              prop(t, "mode"),
                            )
                            let v_value : V = call(
                              prop(audited, "variants"),
                              "find",
                              [
                                v((v_value : V) => {
                                  v(
                                    same(prop(v_value, "mode"), prop(t, "mode")),
                                  )
                                }),
                              ],
                            )
                            if truthy(
                                fallback(
                                  fallback(
                                    fallback(
                                      fallback(
                                        fallback(v(!truthy(other)), () => {
                                          v(
                                            !same(
                                              prop(v_value, "reference_sha256"),
                                              prop(other, "reference_sha256"),
                                            ),
                                          )
                                        }),
                                        () => {
                                          v(
                                            !same(
                                              prop(v_value, "physical_sha256"),
                                              prop(
                                                other, "recorded_pose_sha256",
                                              ),
                                            ),
                                          )
                                        },
                                      ),
                                      () => {
                                        v(
                                          number(
                                            call(global_value("Math"), "abs", [
                                              v(
                                                number(
                                                  prop(
                                                    prop(other, "reference"),
                                                    "frame_499_m",
                                                  ),
                                                ) -
                                                number(
                                                  lookup(
                                                    prop(t, "reference_m"),
                                                    v(499),
                                                  ),
                                                ),
                                              ),
                                            ]),
                                          ) >
                                          1.0e-7,
                                        )
                                      },
                                    ),
                                    () => {
                                      v(
                                        number(
                                          call(global_value("Math"), "abs", [
                                            v(
                                              number(
                                                prop(
                                                  prop(other, "reference"),
                                                  "peak_m",
                                                ),
                                              ) -
                                              number(
                                                call(
                                                  global_value("Math"),
                                                  "max",
                                                  spread([
                                                    v(
                                                      call(
                                                        global_value("Array"),
                                                        "from",
                                                        [prop(t, "reference_m")],
                                                      ),
                                                    ),
                                                  ]).cast(),
                                                ),
                                              ),
                                            ),
                                          ]),
                                        ) >
                                        1.0e-7,
                                      )
                                    },
                                  ),
                                  () => {
                                    v(
                                      number(
                                        call(global_value("Math"), "abs", [
                                          v(
                                            number(
                                              prop(
                                                prop(other, "recorded_pose"),
                                                "peak_m",
                                              ),
                                            ) -
                                            number(
                                              call(
                                                global_value("Math"),
                                                "max",
                                                spread([
                                                  v(
                                                    call(
                                                      global_value("Array"),
                                                      "from",
                                                      [
                                                        prop(
                                                          t, "recorded_pose_m",
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ]).cast(),
                                              ),
                                            ),
                                          ),
                                        ]),
                                      ) >
                                      1.0e-7,
                                    )
                                  },
                                ),
                              ) {
                              call(receiver, "error", [
                                combine(
                                  v("Independent contact audit disagrees with "),
                                  prop(t, "mode"),
                                ),
                              ])
                              |> ignore
                            }
                          }
                          invoke(copy, [v("heldout/arm-ik/pair-audit.json")])
                          |> ignore
                          let fine_dir : V = v("heldout/arm-ik/finetune/")
                          let scores : V = invoke(manifest.val, [
                            combine(fine_dir, v("result.json")),
                          ])
                          let tracking : V = invoke(manifest.val, [
                            combine(fine_dir, v("tracking.json")),
                          ])
                          let poses : V = invoke(manifest.val, [
                            combine(fine_dir, v("e1/poses.json")),
                          ])
                          let evaluation : V = invoke(manifest.val, [
                            combine(fine_dir, v("final.json")),
                          ])
                          if truthy(
                              fallback(
                                fallback(
                                  fallback(
                                    fallback(
                                      fallback(
                                        fallback(
                                          fallback(
                                            fallback(
                                              v(
                                                !same(
                                                  prop(
                                                    prop(scores, "actor_sha256"),
                                                    "baseline",
                                                  ),
                                                  prop(
                                                    arm_study, "actor_sha256",
                                                  ),
                                                ),
                                              ),
                                              () => {
                                                v(
                                                  !same(
                                                    prop(
                                                      prop(
                                                        scores, "actor_sha256",
                                                      ),
                                                      "candidate",
                                                    ),
                                                    prop(
                                                      evaluation, "actor_archive_sha256",
                                                    ),
                                                  ),
                                                )
                                              },
                                            ),
                                            () => {
                                              v(
                                                !same(
                                                  prop(tracking, "panel_sha256"),
                                                  prop(panel, "panel_sha256"),
                                                ),
                                              )
                                            },
                                          ),
                                          () => {
                                            v(
                                              !same(
                                                lookup(
                                                  prop(tracking, "actor_sha256"),
                                                  v(1),
                                                ),
                                                prop(
                                                  prop(scores, "actor_sha256"),
                                                  "candidate",
                                                ),
                                              ),
                                            )
                                          },
                                        ),
                                        () => {
                                          v(
                                            !same(
                                              lookup(
                                                prop(tracking, "actor_sha256"),
                                                v(0),
                                              ),
                                              prop(
                                                prop(scores, "actor_sha256"),
                                                "baseline",
                                              ),
                                            ),
                                          )
                                        },
                                      ),
                                      () => {
                                        v(
                                          !same(
                                            prop(
                                              prop(
                                                scores, "development_motions",
                                              ),
                                              "length",
                                            ),
                                            v(40),
                                          ),
                                        )
                                      },
                                    ),
                                    () => {
                                      v(
                                        !same(
                                          prop(
                                            prop(scores, "fresh_motions"),
                                            "length",
                                          ),
                                          v(21),
                                        ),
                                      )
                                    },
                                  ),
                                  () => {
                                    v(
                                      !same(
                                        prop(prop(poses, "clips"), "length"),
                                        v(40),
                                      ),
                                    )
                                  },
                                ),
                                () => {
                                  v(
                                    !same(
                                      call(global_value("JSON"), "stringify", [
                                        prop(poses, "joints"),
                                      ]),
                                      call(global_value("JSON"), "stringify", [
                                        prop(
                                          prop(prop(panel, "robots"), "e1"),
                                          "joints",
                                        ),
                                      ]),
                                    ),
                                  )
                                },
                              ),
                            ) {
                            call(receiver, "error", [
                              v("Fine-tuning evaluation identities differ"),
                            ])
                            |> ignore
                          }
                          for
                            element_5006 in entries(
                              call(
                                prop(scores, "development_motions"),
                                "entries",
                                [],
                              ),
                            ) {
                            let group_5006 : V = element_5006
                            let i : V = opt(group_5006, "0")
                            let item : V = opt(group_5006, "1")
                            let pose : V = lookup(prop(poses, "clips"), i)
                            let roll : V = lookup(
                              prop(evaluation, "per_clip"),
                              i,
                            )
                            let old : V = call(
                              prop(
                                lookup(prop(arm_study, "clips"), i),
                                "variants",
                              ),
                              "find",
                              [
                                v((v_value : V) => {
                                  v(
                                    same(
                                      prop(v_value, "mode"),
                                      v("arms-guarded"),
                                    ),
                                  )
                                }),
                              ],
                            )
                            if truthy(
                                fallback(
                                  fallback(
                                    fallback(
                                      fallback(
                                        fallback(
                                          fallback(
                                            fallback(
                                              fallback(
                                                v(
                                                  !same(
                                                    prop(item, "motion"),
                                                    prop(
                                                      lookup(
                                                        prop(panel, "clips"),
                                                        i,
                                                      ),
                                                      "id",
                                                    ),
                                                  ),
                                                ),
                                                () => {
                                                  v(
                                                    !same(
                                                      prop(item, "motion"),
                                                      prop(roll, "clip_id"),
                                                    ),
                                                  )
                                                },
                                              ),
                                              () => {
                                                v(
                                                  !same(
                                                    prop(item, "motion"),
                                                    prop(pose, "id"),
                                                  ),
                                                )
                                              },
                                            ),
                                            () => {
                                              v(
                                                !same(
                                                  prop(item, "baseline_return"),
                                                  prop(old, "normalized_return"),
                                                ),
                                              )
                                            },
                                          ),
                                          () => {
                                            v(
                                              !same(
                                                prop(item, "reference_sha256"),
                                                prop(old, "reference_sha256"),
                                              ),
                                            )
                                          },
                                        ),
                                        () => {
                                          v(
                                            !same(
                                              prop(item, "candidate_return"),
                                              prop(roll, "normalized_return"),
                                            ),
                                          )
                                        },
                                      ),
                                      () => {
                                        v(
                                          !same(
                                            prop(item, "candidate_steps"),
                                            prop(roll, "executed_steps"),
                                          ),
                                        )
                                      },
                                    ),
                                    () => {
                                      v(
                                        !same(
                                          prop(pose, "frames"),
                                          combine(
                                            prop(roll, "executed_steps"),
                                            v(1),
                                          ),
                                        ),
                                      )
                                    },
                                  ),
                                  () => {
                                    v(
                                      !same(
                                        prop(pose, "file"),
                                        combine(i, v(".f32")),
                                      ),
                                    )
                                  },
                                ),
                              ) {
                              call(receiver, "error", [
                                combine(
                                  v("Fine-tuning rollout differs: "),
                                  prop(item, "motion"),
                                ),
                              ])
                              |> ignore
                            }
                            invoke(copy, [
                              combine(
                                combine(fine_dir, v("e1/")),
                                prop(pose, "file"),
                              ),
                              prop(pose, "sha256"),
                            ])
                            |> ignore
                          }
                          for
                            name in entries(
                              sequence([
                                v("result.json"),
                                v("tracking.json"),
                                v("final.json"),
                                v("e1/poses.json"),
                              ]),
                            ) {
                            invoke(copy, [combine(fine_dir, name)]) |> ignore
                          }
                          for run in entries(prop(arm_study, "runs")) {
                            if truthy(
                                v(
                                  !truthy(
                                    call(
                                      sequence([
                                        v("original"),
                                        v("shoulders"),
                                        v("elbows"),
                                        v("both"),
                                        v("arms-only"),
                                        v("arms-guarded"),
                                      ]),
                                      "includes",
                                      [prop(run, "mode")],
                                    ),
                                  ),
                                ),
                              ) {
                              call(receiver, "error", [
                                v("Unknown IK study variant"),
                              ])
                              |> ignore
                            }
                            invoke(copy, [
                              combine(
                                combine(v("heldout/arm-ik/"), prop(run, "mode")),
                                v("/references.json"),
                              ),
                              prop(run, "references_sha256"),
                            ])
                            |> ignore
                            invoke(copy, [
                              combine(
                                combine(v("heldout/arm-ik/"), prop(run, "mode")),
                                v("/final.json"),
                              ),
                              prop(run, "report_sha256"),
                            ])
                            |> ignore
                          }
                          for
                            element_6247 in entries(
                              call(prop(panel, "clips"), "entries", []),
                            ) {
                            let group_6247 : V = element_6247
                            let i : V = opt(group_6247, "0")
                            let clip : V = opt(group_6247, "1")
                            let guarded : V = call(
                              prop(
                                lookup(prop(arm_study, "clips"), i),
                                "variants",
                              ),
                              "find",
                              [
                                v((v_value : V) => {
                                  v(
                                    same(
                                      prop(v_value, "mode"),
                                      v("arms-guarded"),
                                    ),
                                  )
                                }),
                              ],
                            )
                            if truthy(v(!truthy(guarded))) {
                              call(receiver, "error", [
                                v("Missing geometry-checked E1 pose track"),
                              ])
                              |> ignore
                            }
                            invoke(copy, [
                              combine(
                                combine(v("heldout/arm-ik/arms-guarded/e1/"), i),
                                v(".f32"),
                              ),
                              prop(guarded, "physical_sha256"),
                            ])
                            |> ignore
                            invoke(copy, [
                              combine(
                                combine(v("heldout/orientation/"), i),
                                v(".f32"),
                              ),
                              prop(
                                lookup(prop(orientation, "clips"), i),
                                "sha256",
                              ),
                            ])
                            |> ignore
                            if truthy(
                                v(
                                  !same(
                                    prop(
                                      lookup(prop(workflow, "clips"), i),
                                      "id",
                                    ),
                                    prop(clip, "id"),
                                  ),
                                ),
                              ) {
                              call(receiver, "error", [
                                v("Workflow clip mismatch"),
                              ])
                              |> ignore
                            }
                            for robot in entries(sequence([v("g1"), v("e1")])) {
                              let group_6763 : V = lookup(
                                lookup(prop(workflow, "clips"), i),
                                robot,
                              )
                              let file : V = prop(group_6763, "file")
                              let sha256 : V = prop(group_6763, "sha256")
                              invoke(copy, [
                                combine(v("heldout/workflow/"), file),
                                sha256,
                              ])
                              |> ignore
                            }
                            for key in entries(sequence([v("g1"), v("e1")])) {
                              let track : V = lookup(clip, key)
                              invoke(copy, [
                                combine(
                                  v("heldout/tracks/"),
                                  prop(track, "file"),
                                ),
                                prop(track, "sha256"),
                              ])
                              |> ignore
                            }
                          }
                          for
                            element_7060 in entries(
                              sequence([
                                sequence([
                                  v("g1"),
                                  v("heldout/g1-model/"),
                                  v("UNITREE-LICENSE.txt"),
                                ]),
                                sequence([
                                  v("e1"),
                                  v("e1/assets/"),
                                  v("NOETIX-LICENSE.txt"),
                                ]),
                              ]),
                            ) {
                            let group_7060 : V = element_7060
                            let key : V = opt(group_7060, "0")
                            let dir : V = opt(group_7060, "1")
                            let license : V = opt(group_7060, "2")
                            let model : V = invoke(manifest.val, [
                              combine(dir, v("manifest.json")),
                            ])
                            if truthy(
                                v(
                                  !same(
                                    prop(model, "scene_sha256"),
                                    prop(
                                      lookup(prop(panel, "robots"), key),
                                      "scene_sha256",
                                    ),
                                  ),
                                ),
                              ) {
                              call(receiver, "error", [
                                combine(v("Scene mismatch: "), key),
                              ])
                              |> ignore
                            }
                            let group_7394 : V = model
                            let format : V = prop(group_7394, "format")
                            let scene_sha256 : V = prop(
                              group_7394, "scene_sha256",
                            )
                            let meshes : V = prop(group_7394, "meshes")
                            let info : V = obj([
                              ("format", format),
                              ("scene_sha256", scene_sha256),
                              ("meshes", meshes),
                            ])
                            if truthy(v(same(key, v("e1")))) {
                              let group_7541 : V = prop(model, "robot")
                              let joints : V = prop(group_7541, "joints")
                              let default_q : V = prop(group_7541, "default_q")
                              put(
                                info,
                                "robot",
                                obj([
                                  ("joints", joints),
                                  ("default_q", default_q),
                                ]),
                              )
                              |> ignore
                            }
                            invoke(emit, [
                              combine(dir, v("manifest.json")),
                              call(global_value("JSON"), "stringify", [info]),
                            ])
                            |> ignore
                            invoke(copy, [
                              combine(dir, v("scene.xml")),
                              scene_sha256,
                            ])
                            |> ignore
                            invoke(copy, [combine(dir, license)]) |> ignore
                            for
                              mesh in entries(
                                call(global_value("Object"), "values", [meshes]),
                              ) {
                              invoke(copy, [
                                combine(dir, prop(mesh, "file")),
                                prop(mesh, "sha256"),
                              ])
                              |> ignore
                            }
                          }
                          for
                            name in entries(
                              sequence([
                                v("inter-OFL.txt"),
                                v("intertight-OFL.txt"),
                              ]),
                            ) {
                            invoke(copy, [combine(v("g1/licenses/"), name)])
                            |> ignore
                          }
                          undef()
                        }),
                      ]),
                    ),
                  ]),
                ),
              ]),
            ]),
          ),
        ]),
      ]),
    ),
  ])
}
