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
  truthy,
  same,
  combine,
  obj,
  sequence,
  entries,
  spread,
  fallback,
  optional_method,
  absent,
}

///|
let experiments : Ref[V] = Ref(undef())

///|
let order : Ref[V] = Ref(undef())

///|
fn motion_picker(arg_0 : V) -> V {
  let group_523 : V = arg_0
  let list : V = prop(group_523, "list")
  let search : V = prop(group_523, "search")
  let summary : V = prop(group_523, "summary")
  let choose : V = prop(group_523, "choose")
  let shuffle : V = prop(group_523, "shuffle")
  let experiment : V = prop(group_523, "experiment")
  let settings : V = prop(group_523, "settings")
  let mut clips : V = sequence([])
  let mut active : V = absent
  let open_value : V = make(global_value("Set"), [])
  fn btn(text : V, fn_value : V, cls : V) -> V {
    let b : V = call(global_value("document"), "createElement", [v("button")])
    put(b, "type", v("button")) |> ignore
    put(b, "className", cls) |> ignore
    put(b, "textContent", text) |> ignore
    put(b, "onclick", fn_value) |> ignore
    return b
  }
  fn draw() -> V {
    let term : V = call(
      call(prop(search, "value"), "trim", []),
      "toLowerCase",
      [],
    )
    let fragment : V = call(
      global_value("document"),
      "createDocumentFragment",
      [],
    )
    let mut rendered : V = v(0)
    for
      group in entries(
        sequence(
          spread([
            v(call(global_value("Array"), "from", [order.val])),
            sequence([v("Experiments")]),
          ]).cast(),
        ),
      ) {
      let exp : V = v(same(group, v("Experiments")))
      let group_match : V = call(call(group, "toLowerCase", []), "includes", [
        term,
      ])
      let rows : V = if truthy(exp) {
        call(experiments.val, "map", [
          v((arg_0 : V) => {
            let group_1204 : V = arg_0
            let id : V = opt(group_1204, "0")
            let label : V = opt(group_1204, "1")
            obj([("id", id), ("label", label)])
          }),
        ])
      } else {
        call(clips, "filter", [v((c : V) => v(same(prop(c, "group"), group)))])
      }
      let matches : V = call(rows, "filter", [
        v((r : V) => {
          fallback(group_match, () => {
            call(
              call(
                call(sequence([prop(r, "label"), prop(r, "name")]), "join", [
                  v(" "),
                ]),
                "toLowerCase",
                [],
              ),
              "includes",
              [term],
            )
          })
        }),
      ])
      if truthy(v(!truthy(prop(matches, "length")))) {
        continue
      }
      let section : V = call(global_value("document"), "createElement", [
        v("div"),
      ])
      let header : V = call(global_value("document"), "createElement", [
        v("div"),
      ])
      let expanded : V = fallback(v(!same(term, v(""))), () => {
        call(open_value, "has", [group])
      })
      let folder : V = btn(
        group,
        v(() => {
          if truthy(call(open_value, "has", [group])) {
            call(open_value, "delete", [group]) |> ignore
          } else {
            call(open_value, "add", [group]) |> ignore
          }
          draw() |> ignore
          optional_method(
            call(
              call(global_value("Array"), "from", [
                call(list, "querySelectorAll", [v(".folder-name")]),
              ]),
              "find",
              [v((b : V) => v(same(prop(prop(b, "dataset"), "group"), group)))],
            ),
            "focus",
            [obj([("preventScroll", v(true))])],
          )
          |> ignore
          undef()
        }),
        v("folder-name"),
      )
      put(prop(folder, "dataset"), "group", group) |> ignore
      call(folder, "setAttribute", [
        v("aria-expanded"),
        invoke(global_value("String"), [expanded]),
      ])
      |> ignore
      let total : V = call(global_value("document"), "createElement", [
        v("small"),
      ])
      put(total, "textContent", prop(matches, "length")) |> ignore
      call(folder, "append", [total]) |> ignore
      put(header, "className", v("folder-row")) |> ignore
      call(header, "append", [folder]) |> ignore
      if truthy(v(!truthy(exp))) {
        let start : V = btn(
          v("⤨"),
          v(() => invoke(shuffle, [matches, group])),
          v("folder-shuffle"),
        )
        call(start, "setAttribute", [
          v("aria-label"),
          combine(v("Shuffle "), group),
        ])
        |> ignore
        put(start, "title", v("Play folder in shuffled order")) |> ignore
        call(header, "append", [start]) |> ignore
      }
      call(section, "append", [header]) |> ignore
      if truthy(expanded) {
        let inner : V = call(global_value("document"), "createElement", [
          v("div"),
        ])
        put(inner, "className", v("folder-items")) |> ignore
        for r in entries(matches) {
          let b : V = btn(
            prop(r, "label"),
            v(() => {
              if truthy(exp) {
                invoke(experiment, [prop(r, "id")])
              } else {
                invoke(choose, [prop(r, "index")])
              }
            }),
            v("motion-item"),
          )
          if truthy(v(!truthy(exp))) {
            put(b, "title", prop(r, "name")) |> ignore
            put(
              prop(b, "dataset"),
              "index",
              invoke(global_value("String"), [prop(r, "index")]),
            )
            |> ignore
            call(b, "setAttribute", [
              v("aria-pressed"),
              invoke(global_value("String"), [v(same(active, prop(r, "index")))]),
            ])
            |> ignore
          }
          call(inner, "append", [b]) |> ignore
        }
        call(section, "append", [inner]) |> ignore
      }
      call(fragment, "append", [section]) |> ignore
      ({
        rendered = combine(rendered, prop(matches, "length"))
        rendered
      })
      |> ignore
    }
    if truthy(v(!truthy(rendered))) {
      let none : V = call(global_value("document"), "createElement", [v("p")])
      put(none, "textContent", v("No matching motions or experiments."))
      |> ignore
      call(fragment, "append", [none]) |> ignore
    }
    call(list, "replaceChildren", [fragment]) |> ignore
    put(
      summary,
      "textContent",
      combine(
        combine(
          combine(prop(clips, "length"), v(" motions · ")),
          prop(experiments.val, "length"),
        ),
        v(" experiments"),
      ),
    )
    |> ignore
    undef()
  }
  put(search, "oninput", v(draw)) |> ignore
  let more : V = btn(v("Settings ›"), settings, v("picker-settings"))
  call(summary, "after", [more]) |> ignore
  return obj([
    (
      "setClips",
      v((rows : V) => {
        ({
          clips = rows
          clips
        })
        |> ignore
        draw() |> ignore
        undef()
      }),
    ),
    (
      "select",
      v((i : V) => {
        ({
          active = i
          active
        })
        |> ignore
        for b in entries(call(list, "querySelectorAll", [v("[data-index]")])) {
          call(b, "setAttribute", [
            v("aria-pressed"),
            invoke(global_value("String"), [
              v(
                same(
                  invoke(global_value("Number"), [
                    prop(prop(b, "dataset"), "index"),
                  ]),
                  i,
                ),
              ),
            ]),
          ])
          |> ignore
        }
        undef()
      }),
    ),
    (
      "clearSearch",
      v(() => {
        put(search, "value", v("")) |> ignore
        draw() |> ignore
        undef()
      }),
    ),
  ])
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  experiments.val = sequence([
    sequence([v("nominal"), v("Normal tracking")]),
    sequence([v("off"), v("Policy off")]),
    sequence([v("slip"), v("Slippery floor")]),
    sequence([v("noise"), v("Noisy actions")]),
    sequence([v("push"), v("Pelvis push")]),
    sequence([v("early"), v("Early checkpoint")]),
  ])
  order.val = sequence([
    v("Acrobatics"),
    v("Contact rich"),
    v("Manipulation"),
    v("Locomotion"),
    v("Dance"),
    v("LAFAN1"),
    v("Evaluation panel"),
  ])
  obj([("experiments", experiments.val), ("motionPicker", v(motion_picker))])
}
