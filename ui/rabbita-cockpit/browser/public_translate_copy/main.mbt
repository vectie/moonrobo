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
  same,
  combine,
  obj,
  sequence,
  entries,
  fallback,
  coalesce,
  then_value,
  default_value,
  absent,
}

///|
fn create_copy_translator(messages : V, arg_1 : V) -> V {
  let templates : V = default_value(arg_1, () => sequence([]))
  let english : V = call(global_value("Object"), "create", [absent])
  let chinese : V = call(global_value("Object"), "assign", [
    call(global_value("Object"), "create", [absent]),
    messages,
  ])
  for
    element_337 in entries(call(global_value("Object"), "entries", [messages])) {
    let group_337 : V = element_337
    let en : V = opt(group_337, "0")
    let zh : V = opt(group_337, "1")
    put(english, string(zh), coalesce(lookup(english, zh), () => en)) |> ignore
  }
  let escape : V = v((value : V) => {
    call(value, "replace", [
      make(global_value("RegExp"), [v("[.*+?^${}()|[\\]\\\\]"), v("g")]),
      v("\\$&"),
    ])
  })
  let counts : V = make(global_value("Set"), [
    sequence([
      v("count"),
      v("shown"),
      v("total"),
      v("pass"),
      v("passing"),
      v("failed"),
      v("falls"),
      v("replays"),
      v("seed"),
      v("done"),
      v("percent"),
      v("blockers"),
      v("actions"),
      v("links"),
      v("joints"),
      v("visuals"),
      v("collisions"),
      v("inertials"),
      v("materials"),
      v("extensions"),
      v("parent"),
      v("child"),
      v("loaded"),
      v("undo"),
      v("redo"),
    ]),
  ])
  fn compile(source : V, target : V) -> V {
    let names : V = sequence([])
    let mut cursor : V = v(0)
    let mut pattern : V = v("^")
    for
      match_value in entries(
        call(source, "matchAll", [
          make(global_value("RegExp"), [
            v("\\{([A-Za-z][A-Za-z0-9_]*)\\}"),
            v("g"),
          ]),
        ]),
      ) {
      ({
        pattern = combine(
          pattern,
          combine(
            invoke(escape, [
              call(source, "slice", [cursor, prop(match_value, "index")]),
            ]),
            if truthy(call(counts, "has", [lookup(match_value, v(1))])) {
              v("([0-9,]+)")
            } else {
              v("(.+?)")
            },
          ),
        )
        pattern
      })
      |> ignore
      call(names, "push", [lookup(match_value, v(1))]) |> ignore
      ({
        cursor = combine(
          prop(match_value, "index"),
          prop(lookup(match_value, v(0)), "length"),
        )
        cursor
      })
      |> ignore
    }
    return obj([
      (
        "regex",
        make(global_value("RegExp"), [
          combine(
            combine(pattern, invoke(escape, [call(source, "slice", [cursor])])),
            v("$"),
          ),
        ]),
      ),
      ("names", names),
      ("target", target),
    ])
  }
  let patterns : V = obj([
    (
      "zh-Hans",
      call(templates, "map", [
        v((arg_0 : V) => {
          let group_1241 : V = arg_0
          let source : V = prop(group_1241, "source")
          let target : V = prop(group_1241, "target")
          compile(source, target)
        }),
      ]),
    ),
    (
      "en-US",
      call(templates, "map", [
        v((arg_0 : V) => {
          let group_1318 : V = arg_0
          let source : V = prop(group_1318, "source")
          let target : V = prop(group_1318, "target")
          compile(target, source)
        }),
      ]),
    ),
  ])
  let mut translate_copy : V = undef()
  translate_copy = v((text : V, locale : V) => {
    let catalog : V = if truthy(v(same(locale, v("zh-Hans")))) {
      chinese
    } else {
      english
    }
    let leading : V = lookup(
      call(text, "match", [make(global_value("RegExp"), [v("^\\s*"), v("")])]),
      v(0),
    )
    let trailing : V = lookup(
      call(text, "match", [make(global_value("RegExp"), [v("\\s*$"), v("")])]),
      v(0),
    )
    let core : V = call(text, "trim", [])
    let mut translated : V = lookup(catalog, core)
    if truthy(v(same(translated, undef()))) {
      for
        pattern in entries(
          fallback(lookup(patterns, locale), () => sequence([])),
        ) {
        let match_value : V = call(core, "match", [prop(pattern, "regex")])
        if truthy(v(!truthy(match_value))) {
          continue
        }
        let params : V = call(global_value("Object"), "fromEntries", [
          call(prop(pattern, "names"), "map", [
            v((name : V, i : V) => {
              sequence([
                name,
                coalesce(
                  lookup(catalog, lookup(match_value, combine(i, v(1)))),
                  () => lookup(match_value, combine(i, v(1))),
                ),
              ])
            }),
          ]),
        ])
        ({
          translated = call(prop(pattern, "target"), "replace", [
            make(global_value("RegExp"), [
              v("\\{([A-Za-z][A-Za-z0-9_]*)\\}"),
              v("g"),
            ]),
            v((__value : V, name : V) => lookup(params, name)),
          ])
          translated
        })
        |> ignore
        break
      }
    }
    if truthy(v(same(translated, undef()))) {
      let suffix : V = call(core, "match", [
        make(global_value("RegExp"), [v("^(.*?)\\s*([↗↓×])$"), v("")]),
      ])
      if truthy(suffix) {
        let label : V = invoke(translate_copy, [lookup(suffix, v(1)), locale])
        if truthy(v(!same(label, lookup(suffix, v(1))))) {
          ({
            translated = combine(combine(label, v(" ")), lookup(suffix, v(2)))
            translated
          })
          |> ignore
        }
      }
    }
    if truthy(
        then_value(v(same(translated, undef())), () => {
          call(core, "includes", [v(" · ")])
        }),
      ) {
      ({
        translated = call(
          call(call(core, "split", [v(" · ")]), "map", [
            v((part : V) => invoke(translate_copy, [part, locale])),
          ]),
          "join",
          [v(" · ")],
        )
        translated
      })
      |> ignore
    }
    return if truthy(v(same(translated, undef()))) {
      text
    } else {
      combine(combine(leading, translated), trailing)
    }
  })
  translate_copy
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  obj([("createCopyTranslator", v(create_copy_translator))])
}
