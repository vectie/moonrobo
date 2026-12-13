///|
using @host {type V, v, undef, obj}

///|
let task_messages : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  task_messages.val = obj([
    ("Task review", v("任务审核")),
    ("Loading task-message review", v("正在读取任务审核信息")),
    (
      "Opening submitted task-message review",
      v("正在读取已提交任务的审核信息"),
    ),
    (
      "This run records generated telemetry for offline review.",
      v("此任务会记录模拟生成的遥测数据，供离线回看。"),
    ),
    ("Saved messages", v("历史消息")),
    ("Saved stage", v("当时阶段")),
    ("Review required", v("需要审核")),
    ("Evaluation required", v("需要评估")),
    ("Approval required", v("需要批准")),
    ("Connection required", v("需要连接机器人")),
    ("Ready for dispatch", v("当时已就绪")),
    ("Dispatch recorded", v("已有调度记录")),
    ("Execution recorded", v("已有执行回执")),
    ("Unknown stage", v("阶段未知")),
    ("Saved route", v("当时的路由")),
    ("Saved next route", v("当时的下一步路由")),
    ("Saved review requirement", v("当时是否需要审核")),
    ("Approval recorded", v("曾获批准")),
    (
      "Saved approvals do not authorize a new command.",
      v("历史批准不能用于执行新命令。"),
    ),
    ("Plan allowed physical execution", v("当时的计划允许实机执行")),
    ("Plan blocked physical execution", v("当时的计划禁止实机执行")),
    ("Physical permission unknown", v("当时的实机权限未知")),
    ("Unknown task", v("任务未知")),
    ("Time unknown", v("时间未知")),
    ("Last task status", v("上次任务状态")),
    ("Message details", v("消息详情")),
    ("Error details", v("错误详情")),
    (
      "needs-review: Task message needs operator review before a command intent exists.",
      v("待审核：生成指令前需先审核任务消息。"),
    ),
    (
      "needs-dry-run: Collect dry-run evidence for the message-derived intent.",
      v("待试运行：需要收集任务指令的试运行记录。"),
    ),
    (
      "needs-approval: Record operator approval for the reviewed task message.",
      v("待批准：需要记录操作员对该任务的批准。"),
    ),
    (
      "runtime-unhealthy: The physical runtime process is active but bridge telemetry is not reachable.",
      v(
        "连接异常：实机进程正在运行，但无法读取桥接遥测。",
      ),
    ),
    (
      "completed: Task message has an executed receipt and bridge dispatch evidence.",
      v("已执行：已有执行回执和桥接调度记录。"),
    ),
    (
      "failed: Task message has a failed execution receipt; inspect bridge response evidence.",
      v("执行失败：已收到失败回执，请检查桥接响应记录。"),
    ),
    (
      "dispatched: Task message has bridge dispatch evidence; inspect receipt status.",
      v("已调度：已有桥接调度记录，请检查回执状态。"),
    ),
    ("Opening...", v("正在打开…")),
    ("Continuing...", v("正在继续…")),
    ("Check Runtime", v("检查运行状态")),
    ("Dry Run", v("试运行")),
    ("Approve", v("批准")),
    ("Loading saved replies…", v("正在读取历史回复…")),
    (
      "Could not load saved replies. Refresh to retry.",
      v("无法读取历史回复。请刷新重试。"),
    ),
    ("Refresh to load saved replies.", v("刷新后可读取历史回复。")),
    ("No Robo conversation loaded", v("尚未读取 Robo 对话")),
    ("Loading Robo conversation", v("正在读取 Robo 对话")),
    ("Refresh messages", v("刷新消息")),
    ("Loading saved messages…", v("正在读取历史消息…")),
    (
      "Could not load saved messages. Refresh to retry.",
      v("无法读取历史消息。请刷新重试。"),
    ),
    ("Refresh to load saved messages.", v("刷新后可读取历史消息。")),
    ("No saved messages.", v("暂无历史消息。")),
  ])
  obj([("taskMessages", task_messages.val)])
}
