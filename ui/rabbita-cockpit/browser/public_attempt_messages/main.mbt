///|
using @host {type V, v, undef, obj}

///|
let attempt_messages : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  attempt_messages.val = obj([
    ("Unknown", v("未知")),
    ("Needs review", v("待核对")),
    ("Execution failed", v("执行失败")),
    ("Feedback", v("反馈")),
    ("Captured", v("采集时间")),
    ("Stale", v("已过期")),
    ("Invalid feedback", v("反馈无效")),
    ("Conflicting evidence", v("证据不一致")),
    ("Unconfirmed", v("未确认")),
    (
      "The saved evidence does not confirm the outcome.",
      v("现有记录无法确认执行结果。"),
    ),
    ("Robot on record", v("记录中的机器人")),
    ("Source files", v("源文件")),
    ("Open attempt", v("查看本次执行")),
    ("Recent work", v("最近工作")),
    (
      "Select an attempt to inspect its feedback.",
      v("选择一条执行记录，查看对应反馈。"),
    ),
    (
      "These records share an identifier. Check each receipt before proceeding.",
      v("这些记录的标识相同。请逐一核对回执后再继续。"),
    ),
    (
      "This selection is no longer available. Clear the filter to review the current records.",
      v("找不到已选记录。清除筛选后可查看当前记录。"),
    ),
  ])
  obj([("attemptMessages", attempt_messages.val)])
}
