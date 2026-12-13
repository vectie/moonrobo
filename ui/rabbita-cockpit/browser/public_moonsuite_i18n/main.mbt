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
  wrap_exception,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let catalogs : Ref[V] = Ref(undef())

///|
let zh_hans : Ref[V] = Ref(undef())

///|
let zh_hans_templates : Ref[V] = Ref(undef())

///|
let copy_translator : Ref[V] = Ref(undef())

///|
let k_cookie : Ref[V] = Ref(undef())

///|
let k_storage : Ref[V] = Ref(undef())

///|
let k_window_name_prefix : Ref[V] = Ref(undef())

///|
let k_valid_preferences : Ref[V] = Ref(undef())

///|
fn normalized_preference(value : V) -> V {
  return if truthy(call(k_valid_preferences.val, "has", [value])) {
    value
  } else {
    absent
  }
}

///|
fn window_name_preference() -> V {
  return if truthy(
      call(prop(global_value("window"), "name"), "startsWith", [
        k_window_name_prefix.val,
      ]),
    ) {
    normalized_preference(
      call(prop(global_value("window"), "name"), "slice", [
        prop(k_window_name_prefix.val, "length"),
      ]),
    )
  } else {
    absent
  }
}

///|
fn selected_preference() -> V {
  let query : V = normalized_preference(
    call(
      make(global_value("URLSearchParams"), [
        prop(global_value("location"), "search"),
      ]),
      "get",
      [v("locale")],
    ),
  )
  let cookie : V = call(prop(global_value("document"), "cookie"), "match", [
    make(global_value("RegExp"), [
      combine(combine(v("(?:^|; )"), k_cookie.val), v("=([^;]+)")),
    ]),
  ])
  let stored_cookie : V = if truthy(cookie) {
    normalized_preference(
      invoke(global_value("decodeURIComponent"), [lookup(cookie, v(1))]),
    )
  } else {
    absent
  }
  let mut stored : V = absent
  let attempted = wrap_exception(() => {
    ({
      stored = normalized_preference(
        call(global_value("localStorage"), "getItem", [k_storage.val]),
      )
      stored
    })
    |> ignore
    fallthrough
  })
  match attempted {
    Ok(value) => if !same(value, fallthrough) { return value }
    Err(thrown) => ignore(thrown)
  }
  return fallback(
    fallback(
      fallback(fallback(query, () => stored_cookie), () => {
        window_name_preference()
      }),
      () => stored,
    ),
    () => v("system"),
  )
}

///|
fn selected_locale() -> V {
  let preference : V = selected_preference()
  let raw_value : V = if truthy(v(same(preference, v("system")))) {
    fallback(
      fallback(
        optional_lookup(prop(global_value("navigator"), "languages"), v(0)),
        () => prop(global_value("navigator"), "language"),
      ),
      () => v("en-US"),
    )
  } else {
    preference
  }
  return if truthy(
      call(
        make(global_value("RegExp"), [
          v("^(zh(?:-|_)(?:Hans|CN|SG)|zh$)"),
          v("i"),
        ]),
        "test",
        [raw_value],
      ),
    ) {
    v("zh-Hans")
  } else {
    v("en-US")
  }
}

///|
fn store_locale(input_locale : V) -> V {
  let mut locale = input_locale
  ({
    locale = fallback(normalized_preference(locale), () => v("system"))
    locale
  })
  |> ignore
  put(
    global_value("document"),
    "cookie",
    combine(
      combine(
        combine(k_cookie.val, v("=")),
        invoke(global_value("encodeURIComponent"), [locale]),
      ),
      v("; Path=/; Max-Age=31536000; SameSite=Lax"),
    ),
  )
  |> ignore
  let attempted = wrap_exception(() => {
    call(global_value("localStorage"), "setItem", [k_storage.val, locale])
    |> ignore
    fallthrough
  })
  match attempted {
    Ok(value) => if !same(value, fallthrough) { return value }
    Err(thrown) => ignore(thrown)
  }
  put(global_value("window"), "name", combine(k_window_name_prefix.val, locale))
  |> ignore
  let url : V = make(global_value("URL"), [
    prop(global_value("location"), "href"),
  ])
  if truthy(call(prop(url, "searchParams"), "has", [v("locale")])) {
    call(prop(url, "searchParams"), "set", [v("locale"), locale]) |> ignore
    call(global_value("history"), "replaceState", [absent, v(""), url])
    |> ignore
  }
  if truthy(call(global_value("document"), "getElementById", [v("app")])) {
    apply_locale() |> ignore
  } else {
    call(global_value("location"), "reload", []) |> ignore
  }
  undef()
}

///|
fn format_message(message : V, arg_1 : V) -> V {
  let params : V = default_value(arg_1, () => obj([]))
  return call(message, "replace", [
    make(global_value("RegExp"), [v("\\{([A-Za-z][A-Za-z0-9_]*)\\}"), v("g")]),
    v((match_value : V, name : V) => {
      if truthy(
          call(
            prop(prop(global_value("Object"), "prototype"), "hasOwnProperty"),
            "call",
            [params, name],
          ),
        ) {
        invoke(global_value("String"), [lookup(params, name)])
      } else {
        match_value
      }
    }),
  ])
}

///|
fn message(key : V, arg_1 : V) -> V {
  let params : V = default_value(arg_1, () => obj([]))
  let locale : V = selected_locale()
  let template : V = coalesce(
    coalesce(optional_lookup(lookup(catalogs.val, locale), key), () => {
      optional_lookup(lookup(catalogs.val, v("en-US")), key)
    }),
    () => key,
  )
  return format_message(template, params)
}

///|
fn element_params(element : V) -> V {
  let attempted = wrap_exception(() => {
    return call(global_value("JSON"), "parse", [
      fallback(call(element, "getAttribute", [v("data-i18n-params")]), () => {
        v("{}")
      }),
    ])
  })
  match attempted {
    Ok(value) => return value
    Err(thrown) => {
      ignore(thrown)
      return obj([])
    }
  }
}

///|
fn translate_keyed_element(element : V) -> V {
  let key : V = call(element, "getAttribute", [v("data-i18n")])
  if truthy(key) {
    let translated : V = message(key, element_params(element))
    if truthy(v(!same(prop(element, "textContent"), translated))) {
      put(element, "textContent", translated) |> ignore
    }
  }
  for
    attribute in entries(
      sequence([
        v("placeholder"),
        v("title"),
        v("aria-label"),
        v("aria-valuetext"),
        v("alt"),
      ]),
    ) {
    let attribute_key : V = call(element, "getAttribute", [
      combine(v("data-i18n-"), attribute),
    ])
    if truthy(attribute_key) {
      let translated : V = message(attribute_key, element_params(element))
      if truthy(
          v(!same(call(element, "getAttribute", [attribute]), translated)),
        ) {
        call(element, "setAttribute", [attribute, translated]) |> ignore
      }
    }
  }
  undef()
}

///|
fn translate_text(text : V) -> V {
  return invoke(copy_translator.val, [text, selected_locale()])
}

///|
fn translate(root : V) -> V {
  if truthy(
      optional_method(root, "closest", [
        v(
          "[data-i18n-scope=\"content\"],[data-i18n-scope=\"technical\"],[translate=\"no\"]",
        ),
      ]),
    ) {
    return undef()
  }
  for
    element in entries(
      fallback(
        optional_method(root, "querySelectorAll", [
          v(
            "[data-i18n],[data-i18n-placeholder],[data-i18n-title],[data-i18n-aria-label]",
          ),
        ]),
        () => sequence([]),
      ),
    ) {
    if truthy(
        v(
          !truthy(
            call(element, "closest", [
              v(
                "[data-i18n-scope=\"content\"],[data-i18n-scope=\"technical\"],[translate=\"no\"]",
              ),
            ]),
          ),
        ),
      ) {
      translate_keyed_element(element) |> ignore
    }
  }
  if truthy(
      optional_method(root, "matches", [
        v(
          "[data-i18n],[data-i18n-placeholder],[data-i18n-title],[data-i18n-aria-label]",
        ),
      ]),
    ) {
    translate_keyed_element(root) |> ignore
  }
  let walker : V = call(global_value("document"), "createTreeWalker", [
    root,
    prop(global_value("NodeFilter"), "SHOW_TEXT"),
    obj([
      (
        "acceptNode",
        v((node : V) => {
          return if truthy(
              then_value(
                then_value(
                  then_value(
                    call(
                      make(global_value("RegExp"), [v("\\S"), v("")]),
                      "test",
                      [fallback(prop(node, "nodeValue"), () => v(""))],
                    ),
                    () => {
                      v(
                        !truthy(
                          call(
                            sequence([
                              v("SCRIPT"),
                              v("STYLE"),
                              v("CODE"),
                              v("PRE"),
                              v("TEXTAREA"),
                            ]),
                            "includes",
                            [opt(prop(node, "parentElement"), "tagName")],
                          ),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(
                      !truthy(
                        optional_method(
                          prop(node, "parentElement"),
                          "closest",
                          [
                            v(
                              "[data-i18n-scope=\"content\"],[data-i18n-scope=\"technical\"],[translate=\"no\"]",
                            ),
                          ],
                        ),
                      ),
                    )
                  },
                ),
                () => {
                  v(
                    !truthy(
                      optional_method(prop(node, "parentElement"), "closest", [
                        v("[data-i18n]"),
                      ]),
                    ),
                  )
                },
              ),
            ) {
            prop(global_value("NodeFilter"), "FILTER_ACCEPT")
          } else {
            prop(global_value("NodeFilter"), "FILTER_REJECT")
          }
        }),
      ),
    ]),
  ])
  let nodes : V = sequence([])
  while truthy(call(walker, "nextNode", [])) {
    call(nodes, "push", [prop(walker, "currentNode")]) |> ignore
  }
  for node in entries(nodes) {
    let translated : V = translate_text(
      fallback(prop(node, "nodeValue"), () => v("")),
    )
    if truthy(v(!same(prop(node, "nodeValue"), translated))) {
      put(node, "nodeValue", translated) |> ignore
    }
  }
  for
    element in entries(
      fallback(
        optional_method(root, "querySelectorAll", [
          v("[placeholder],[title],[aria-label],[aria-valuetext],[alt]"),
        ]),
        () => sequence([]),
      ),
    ) {
    if truthy(
        call(element, "closest", [
          v(
            "[data-i18n-scope=\"content\"],[data-i18n-scope=\"technical\"],[translate=\"no\"]",
          ),
        ]),
      ) {
      continue
    }
    for
      attribute in entries(
        sequence([
          v("placeholder"),
          v("title"),
          v("aria-label"),
          v("aria-valuetext"),
          v("alt"),
        ]),
      ) {
      if truthy(call(element, "hasAttribute", [attribute])) {
        let translated : V = translate_text(
          fallback(call(element, "getAttribute", [attribute]), () => v("")),
        )
        if truthy(
            v(!same(call(element, "getAttribute", [attribute]), translated)),
          ) {
          call(element, "setAttribute", [attribute, translated]) |> ignore
        }
      }
    }
  }
  if truthy(
      optional_method(root, "matches", [
        v("[placeholder],[title],[aria-label],[aria-valuetext],[alt]"),
      ]),
    ) {
    for
      attribute in entries(
        sequence([
          v("placeholder"),
          v("title"),
          v("aria-label"),
          v("aria-valuetext"),
          v("alt"),
        ]),
      ) {
      if truthy(call(root, "hasAttribute", [attribute])) {
        let translated : V = translate_text(
          fallback(call(root, "getAttribute", [attribute]), () => v("")),
        )
        if truthy(v(!same(call(root, "getAttribute", [attribute]), translated))) {
          call(root, "setAttribute", [attribute, translated]) |> ignore
        }
      }
    }
  }
  undef()
}

///|
fn install_selector() -> V {
  if truthy(
      call(global_value("document"), "getElementById", [v("moonsuite-language")]),
    ) {
    return undef()
  }
  let label : V = call(global_value("document"), "createElement", [v("label")])
  put(label, "id", v("moonsuite-language")) |> ignore
  call(global_value("Object"), "assign", [
    prop(label, "style"),
    obj([
      ("position", v("fixed")),
      ("right", v("14px")),
      ("bottom", v("14px")),
      ("zIndex", v("2147483647")),
      ("padding", v("6px")),
      ("border", v("1px solid rgba(148,163,184,.45)")),
      ("borderRadius", v("10px")),
      ("background", v("rgba(255,255,255,.94)")),
      ("boxShadow", v("0 8px 28px rgba(15,23,42,.16)")),
    ]),
  ])
  |> ignore
  let select_value : V = call(global_value("document"), "createElement", [
    v("select"),
  ])
  put(
    prop(select_value, "style"),
    "cssText",
    v(
      "border:0;background:transparent;color:#0f172a;font:600 13px system-ui;cursor:pointer",
    ),
  )
  |> ignore
  put(
    select_value,
    "innerHTML",
    v(
      "<option value=\"system\"></option><option value=\"en-US\" lang=\"en\" translate=\"no\">English</option><option value=\"zh-Hans\" lang=\"zh-Hans\" translate=\"no\">简体中文</option>",
    ),
  )
  |> ignore
  put(select_value, "value", selected_preference()) |> ignore
  call(select_value, "addEventListener", [
    v("change"),
    v(() => store_locale(prop(select_value, "value"))),
  ])
  |> ignore
  call(label, "append", [select_value]) |> ignore
  call(prop(global_value("document"), "body"), "append", [label]) |> ignore
  undef()
}

///|
fn apply_locale() -> V {
  let locale : V = selected_locale()
  put(prop(global_value("document"), "documentElement"), "lang", locale)
  |> ignore
  put(prop(global_value("document"), "documentElement"), "dir", v("ltr"))
  |> ignore
  put(
    global_value("document"),
    "title",
    translate_text(prop(global_value("document"), "title")),
  )
  |> ignore
  let chinese : V = v(same(locale, v("zh-Hans")))
  put(
    prop(prop(global_value("document"), "body"), "style"),
    "fontFamily",
    if truthy(chinese) {
      v(
        "'PingFang SC','Microsoft YaHei','Noto Sans CJK SC',system-ui,sans-serif",
      )
    } else {
      v("")
    },
  )
  |> ignore
  translate(prop(global_value("document"), "body")) |> ignore
  let label : V = call(global_value("document"), "getElementById", [
    v("moonsuite-language"),
  ])
  let select_value : V = call(label, "querySelector", [v("select")])
  let language_label : V = if truthy(chinese) {
    v("界面语言")
  } else {
    v("Interface language")
  }
  call(label, "setAttribute", [v("aria-label"), language_label]) |> ignore
  call(select_value, "setAttribute", [v("aria-label"), language_label])
  |> ignore
  put(
    call(select_value, "querySelector", [v("option[value=\"system\"]")]),
    "textContent",
    if truthy(chinese) {
      v("跟随系统")
    } else {
      v("Use system language")
    },
  )
  |> ignore
  undef()
}

///|
fn boot() -> V {
  put(
    global_value("window"),
    "name",
    combine(k_window_name_prefix.val, selected_preference()),
  )
  |> ignore
  install_selector() |> ignore
  apply_locale() |> ignore
  call(
    make(global_value("MutationObserver"), [
      v((records : V) => {
        for record in entries(records) {
          if truthy(v(same(prop(record, "type"), v("childList")))) {
            for node in entries(prop(record, "addedNodes")) {
              if truthy(
                  v(
                    same(
                      prop(node, "nodeType"),
                      prop(global_value("Node"), "ELEMENT_NODE"),
                    ),
                  ),
                ) {
                translate(node) |> ignore
              } else if truthy(
                  then_value(
                    v(
                      same(
                        prop(node, "nodeType"),
                        prop(global_value("Node"), "TEXT_NODE"),
                      ),
                    ),
                    () => prop(node, "parentElement"),
                  ),
                ) {
                translate(prop(node, "parentElement")) |> ignore
              }
            }
          }
          if truthy(
              then_value(v(same(prop(record, "type"), v("characterData"))), () => {
                prop(prop(record, "target"), "parentElement")
              }),
            ) {
            translate(prop(prop(record, "target"), "parentElement")) |> ignore
          }
          if truthy(
              then_value(v(same(prop(record, "type"), v("attributes"))), () => {
                v(
                  same(
                    prop(prop(record, "target"), "nodeType"),
                    prop(global_value("Node"), "ELEMENT_NODE"),
                  ),
                )
              }),
            ) {
            translate(prop(record, "target")) |> ignore
          }
        }
        undef()
      }),
    ]),
    "observe",
    [
      prop(global_value("document"), "body"),
      obj([
        ("childList", v(true)),
        ("characterData", v(true)),
        ("attributes", v(true)),
        (
          "attributeFilter",
          sequence([
            v("placeholder"),
            v("title"),
            v("aria-label"),
            v("aria-valuetext"),
            v("alt"),
            v("data-i18n"),
            v("data-i18n-params"),
          ]),
        ),
        ("subtree", v(true)),
      ]),
    ],
  )
  |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  catalogs.val = obj([
    (
      "en-US",
      obj([
        ("common.refresh", v("Refresh")),
        ("common.save", v("Save")),
        ("common.cancel", v("Cancel")),
        ("common.open", v("Open")),
        ("common.close", v("Close")),
        ("common.search", v("Search")),
        ("common.settings", v("Settings")),
        ("common.loading", v("Loading")),
        ("common.ready", v("Ready")),
        ("common.start", v("Start")),
        ("common.stop", v("Stop")),
        ("common.status", v("Status")),
        ("common.error", v("Error")),
        ("common.delete", v("Delete")),
        ("common.edit", v("Edit")),
        ("common.new", v("New")),
        ("common.back", v("Back")),
        ("robo.robot", v("Robot")),
        ("robo.mission", v("Mission")),
        ("robo.cockpit", v("Cockpit")),
        ("robo.observation", v("Observation")),
        ("robo.approval", v("Approval")),
        ("robo.execute", v("Execute")),
        ("robo.reset", v("Reset")),
        ("robo.select_robot", v("Select robot")),
        ("robo.task_queue", v("Task queue")),
        ("robo.emergency_stop", v("Emergency Stop")),
        ("robo.operate", v("Operate")),
        ("robo.tasks", v("Tasks")),
        ("robo.diagnostics", v("Diagnostics")),
        ("robo.urdf_viewport", v("URDF Viewport")),
        ("robo.embodiment_simulation", v("Embodiment Simulation")),
        ("robo.move", v("Move")),
        ("robo.rotate", v("Rotate")),
        ("robo.apply", v("Apply")),
        ("robo.revert", v("Revert")),
        ("robo.visuals", v("Visuals")),
        ("robo.collisions", v("Collisions")),
        ("robo.safety_gate", v("Safety Gate")),
        ("robo.command_review", v("Command Review")),
        ("robo.duration_ms", v("Duration ms")),
        ("robo.no_command", v("No command submitted")),
        ("robo.evaluate_walk", v("Evaluate Walk")),
        ("robo.collect_dry_run", v("Collect Dry Run")),
        ("robo.approve", v("Approve")),
        ("robo.agent_progress", v("Physical Agent Progress")),
        ("robo.latest_frame", v("Latest Frame")),
        ("robo.latest_receipt", v("Latest Receipt")),
        ("robo.loading_robot", v("Loading robot")),
        ("robo.no_data", v("No data")),
        ("robo.source", v("Source")),
        ("robo.renderer", v("Renderer")),
        ("robo.root_link", v("Root Link")),
        ("robo.mapped", v("Mapped")),
        ("robo.links", v("Links")),
        ("robo.meshes", v("Meshes")),
        ("robo.model_map", v("Model Map")),
        ("robo.telemetry", v("Telemetry")),
        ("robo.issues", v("Issues")),
        ("robo.capability", v("Capability")),
        ("robo.next_action", v("Next Action")),
        ("robo.reason", v("Reason")),
        ("robo.yaw", v("Yaw")),
        ("robo.dry_run", v("Dry Run")),
        ("robo.robot_id", v("Robot ID")),
        ("robo.platform", v("Platform")),
        ("robo.model", v("Model")),
        ("robo.root", v("Root")),
        ("robo.joints", v("Joints")),
        ("robo.sensors", v("Sensors")),
        ("robo.caps", v("Caps")),
        ("robo.complete", v("Complete")),
        ("robo.progress", v("Progress")),
        ("robo.next", v("Next")),
        ("robo.message", v("Message")),
        ("robo.frame", v("Frame")),
        ("robo.captured", v("Captured")),
        ("robo.errors", v("Errors")),
        ("robo.imu", v("IMU")),
        ("robo.operator", v("Operator")),
        ("robo.evidence", v("Evidence")),
        ("robo.receipt_id", v("Receipt ID")),
        ("robo.started", v("Started")),
        ("robo.bridge_error", v("Bridge Error")),
        (
          "robo.dry_run_required",
          v("capability `{capability}` requires a dry-run receipt"),
        ),
      ]),
    ),
    (
      "zh-Hans",
      obj([
        ("common.refresh", v("刷新")),
        ("common.save", v("保存")),
        ("common.cancel", v("取消")),
        ("common.open", v("打开")),
        ("common.close", v("关闭")),
        ("common.search", v("搜索")),
        ("common.settings", v("设置")),
        ("common.loading", v("正在加载")),
        ("common.ready", v("就绪")),
        ("common.start", v("启动")),
        ("common.stop", v("停止")),
        ("common.status", v("状态")),
        ("common.error", v("错误")),
        ("common.delete", v("删除")),
        ("common.edit", v("编辑")),
        ("common.new", v("新建")),
        ("common.back", v("返回")),
        ("robo.robot", v("机器人")),
        ("robo.mission", v("任务")),
        ("robo.cockpit", v("驾驶舱")),
        ("robo.observation", v("观测")),
        ("robo.approval", v("审批")),
        ("robo.execute", v("执行")),
        ("robo.reset", v("重置")),
        ("robo.select_robot", v("选择机器人")),
        ("robo.task_queue", v("任务队列")),
        ("robo.emergency_stop", v("紧急停止")),
        ("robo.operate", v("操作")),
        ("robo.tasks", v("任务")),
        ("robo.diagnostics", v("诊断")),
        ("robo.urdf_viewport", v("URDF 视口")),
        ("robo.embodiment_simulation", v("具身仿真")),
        ("robo.move", v("移动")),
        ("robo.rotate", v("旋转")),
        ("robo.apply", v("应用")),
        ("robo.revert", v("还原")),
        ("robo.visuals", v("视觉模型")),
        ("robo.collisions", v("碰撞模型")),
        ("robo.safety_gate", v("安全门")),
        ("robo.command_review", v("命令审核")),
        ("robo.duration_ms", v("持续时间（毫秒）")),
        ("robo.no_command", v("尚未提交命令")),
        ("robo.evaluate_walk", v("评估行走")),
        ("robo.collect_dry_run", v("收集试运行")),
        ("robo.approve", v("批准")),
        ("robo.agent_progress", v("实体代理进度")),
        ("robo.latest_frame", v("最新帧")),
        ("robo.latest_receipt", v("最新回执")),
        ("robo.loading_robot", v("正在加载机器人")),
        ("robo.no_data", v("暂无数据")),
        ("robo.source", v("来源")),
        ("robo.renderer", v("渲染器")),
        ("robo.root_link", v("根链接")),
        ("robo.mapped", v("已映射")),
        ("robo.links", v("链接")),
        ("robo.meshes", v("网格模型")),
        ("robo.model_map", v("模型映射")),
        ("robo.telemetry", v("遥测")),
        ("robo.issues", v("问题")),
        ("robo.capability", v("能力")),
        ("robo.next_action", v("下一步操作")),
        ("robo.reason", v("原因")),
        ("robo.yaw", v("偏航角")),
        ("robo.dry_run", v("试运行")),
        ("robo.robot_id", v("机器人 ID")),
        ("robo.platform", v("平台")),
        ("robo.model", v("模型")),
        ("robo.root", v("根目录")),
        ("robo.joints", v("关节")),
        ("robo.sensors", v("传感器")),
        ("robo.caps", v("能力集")),
        ("robo.complete", v("完成")),
        ("robo.progress", v("进度")),
        ("robo.next", v("下一步")),
        ("robo.message", v("消息")),
        ("robo.frame", v("帧")),
        ("robo.captured", v("采集时间")),
        ("robo.errors", v("错误")),
        ("robo.imu", v("惯性测量单元")),
        ("robo.operator", v("操作员")),
        ("robo.evidence", v("证据")),
        ("robo.receipt_id", v("回执 ID")),
        ("robo.started", v("开始时间")),
        ("robo.bridge_error", v("桥接错误")),
        (
          "robo.dry_run_required",
          v("能力 `{capability}` 需要试运行回执"),
        ),
      ]),
    ),
  ])
  zh_hans.val = obj([
    ("Refresh", v("刷新")),
    ("Save", v("保存")),
    ("Cancel", v("取消")),
    ("Open", v("打开")),
    ("Close", v("关闭")),
    ("Search", v("搜索")),
    ("Settings", v("设置")),
    ("Loading", v("正在加载")),
    ("Ready", v("就绪")),
    ("Start", v("启动")),
    ("Stop", v("停止")),
    ("Status", v("状态")),
    ("Error", v("错误")),
    ("Delete", v("删除")),
    ("Edit", v("编辑")),
    ("New", v("新建")),
    ("Back", v("返回")),
    ("Robot", v("机器人")),
    ("Mission", v("任务")),
    ("Cockpit", v("驾驶舱")),
    ("Observation", v("观测")),
    ("Approval", v("审批")),
    ("Execute", v("执行")),
    ("Reset", v("重置")),
    ("Select robot", v("选择机器人")),
    ("Task queue", v("任务队列")),
    ("Emergency Stop", v("紧急停止")),
    ("Operate", v("操作")),
    ("Tasks", v("任务")),
    ("Diagnostics", v("诊断")),
    ("URDF Viewport", v("URDF 视口")),
    ("Embodiment Simulation", v("具身仿真")),
    ("Move", v("移动")),
    ("Rotate", v("旋转")),
    ("Apply", v("应用")),
    ("Revert", v("还原")),
    ("Visuals", v("视觉模型")),
    ("Collisions", v("碰撞模型")),
    ("Safety Gate", v("安全门")),
    ("Command Review", v("命令审核")),
    ("Duration ms", v("持续时间（毫秒）")),
    ("No command submitted", v("尚未提交命令")),
    ("Evaluate Walk", v("评估行走")),
    ("Collect Dry Run", v("收集试运行")),
    ("Approve", v("批准")),
    ("Physical Agent Progress", v("实体代理进度")),
    ("Latest Frame", v("最新帧")),
    ("Latest Receipt", v("最新回执")),
    ("Loading robot", v("正在加载机器人")),
    ("No data", v("暂无数据")),
    ("Source", v("来源")),
    ("Renderer", v("渲染器")),
    ("Root Link", v("根链接")),
    ("Mapped", v("已映射")),
    ("Links", v("链接")),
    ("Meshes", v("网格模型")),
    ("Model Map", v("模型映射")),
    ("Telemetry", v("遥测")),
    ("Issues", v("问题")),
    ("Capability", v("能力")),
    ("Next Action", v("下一步操作")),
    ("Reason", v("原因")),
    ("Yaw", v("偏航角")),
    ("Dry Run", v("试运行")),
    ("Robot ID", v("机器人 ID")),
    ("Platform", v("平台")),
    ("Model", v("模型")),
    ("Root", v("根目录")),
    ("Joints", v("关节")),
    ("Sensors", v("传感器")),
    ("Caps", v("能力集")),
    ("Complete", v("完成")),
    ("Progress", v("进度")),
    ("Next", v("下一步")),
    ("Message", v("消息")),
    ("Frame", v("帧")),
    ("Captured", v("采集时间")),
    ("Errors", v("错误")),
    ("IMU", v("惯性测量单元")),
    ("Operator", v("操作员")),
    ("Evidence", v("证据")),
    ("Receipt ID", v("回执 ID")),
    ("Started", v("开始时间")),
    ("Bridge Error", v("桥接错误")),
    (
      "capability `{capability}` requires a dry-run receipt",
      v("能力 `{capability}` 需要试运行回执"),
    ),
  ])
  zh_hans_templates.val = sequence([
    obj([
      ("source", v("capability `{capability}` requires a dry-run receipt")),
      ("target", v("能力 `{capability}` 需要试运行回执")),
    ]),
  ])
  call(global_value("Object"), "assign", [
    zh_hans.val,
    prop(prop(api_bindings, "dependency_0"), "workspaceMessages"),
    prop(prop(api_bindings, "dependency_1"), "learningMessages"),
    prop(prop(api_bindings, "dependency_2"), "statusMessages"),
  ])
  |> ignore
  copy_translator.val = invoke(
    prop(prop(api_bindings, "dependency_3"), "createCopyTranslator"),
    [
      zh_hans.val,
      sequence(
        spread([
          v(call(global_value("Array"), "from", [zh_hans_templates.val])),
          v(
            call(global_value("Array"), "from", [
              prop(prop(api_bindings, "dependency_1"), "learningTemplates"),
            ]),
          ),
          v(
            call(global_value("Array"), "from", [
              prop(prop(api_bindings, "dependency_2"), "statusTemplates"),
            ]),
          ),
        ]).cast(),
      ),
    ],
  )
  k_cookie.val = v("moonsuite_interface_locale")
  k_storage.val = v("moonsuite.interfaceLocale")
  k_window_name_prefix.val = v("moonsuite-locale:")
  k_valid_preferences.val = make(global_value("Set"), [
    sequence([v("system"), v("en-US"), v("zh-Hans")]),
  ])
  put(
    global_value("window"),
    "MoonSuiteI18n",
    call(global_value("Object"), "freeze", [
      obj([
        ("locale", v(selected_locale)),
        ("preference", v(selected_preference)),
        ("message", v(message)),
        ("translate", v(translate)),
        ("translateText", v(translate_text)),
      ]),
    ]),
  )
  |> ignore
  if truthy(v(same(prop(global_value("document"), "readyState"), v("loading")))) {
    call(global_value("document"), "addEventListener", [
      v("DOMContentLoaded"),
      v(boot),
    ])
    |> ignore
  } else {
    boot() |> ignore
  }
  obj([])
}
