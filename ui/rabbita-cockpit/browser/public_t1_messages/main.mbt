///|
using @host {type V, v, undef, obj}

///|
let t1_messages : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  t1_messages.val = obj([
    (
      "Saved comparison unavailable. Choose another plan or refresh.",
      v("原对比计划已不可用。请选择其他计划或刷新。"),
    ),
    ("Choose a comparison", v("选择对比计划")),
    ("Choose a missing report", v("选择待填报告")),
    (
      "Discard the unfinished entry and switch reports?",
      v("放弃尚未录入的内容并切换报告？"),
    ),
    ("Reports saved", v("已保存报告")),
    ("All reports saved", v("已保存全部报告")),
    ("More missing reports", v("更多待填报告")),
    ("Comparison results", v("对比结果")),
    ("Unplanned observations", v("计划外实测记录")),
    ("Offline tabletop simulation", v("离线桌面仿真")),
  ])
  obj([("t1Messages", t1_messages.val)])
}
