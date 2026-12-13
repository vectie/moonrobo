///|
using @host {type V, v, undef, obj}

///|
let diagnostics_messages : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  diagnostics_messages.val = obj([
    ("RoboBook files", v("RoboBook 文件")),
    ("Saved tasks", v("已保存任务")),
    ("Robot memory", v("机器人记忆")),
    ("Tool registry", v("工具注册表")),
    ("Bridge permissions", v("桥接权限")),
    ("Runtime health", v("连接状态")),
    ("Runtime calibration", v("连接校准")),
    ("Runtime validation", v("连接验证")),
    ("Execution records", v("执行记录")),
    ("View history", v("查看历史")),
    ("Open chat", v("打开对话")),
    ("Inspect connection", v("查看连接详情")),
    ("Other checks needing attention", v("其他待处理项")),
    ("Passed checks", v("已通过的检查")),
    (
      "All reported platform checks passed.",
      v("报告中的所有平台检查均已通过。"),
    ),
    ("The readiness report is incomplete.", v("就绪报告不完整。")),
    ("Incomplete", v("不完整")),
    ("Unavailable", v("不可用")),
    ("Readiness report", v("就绪报告")),
    (
      "The report belongs to a different robot or RoboBook.",
      v("该报告来自其他机器人或 RoboBook。"),
    ),
    ("The readiness report is unavailable.", v("暂无就绪报告。")),
    ("Live checks and exercise history", v("实时检查与演练历史")),
    ("Loop and session reports", v("闭环与会话报告")),
    ("Bridge command unavailable", v("桥接命令不可用")),
    ("Bridge command", v("桥接命令")),
    (
      "simulation bridge contract is bounded by the RoboBook profile and exposes simulate.motion only",
      v("RoboBook 限制了仿真桥接权限，仅开放 simulate.motion。"),
    ),
    (
      "simulation bridge must use simulation-only mode and expose simulate.motion",
      v("仿真桥接需使用纯仿真模式并开放 simulate.motion。"),
    ),
    (
      "latest bridge authority contract matches RoboBook and enables physical safety routes",
      v(
        "最新桥接权限协议与 RoboBook 一致，实机安全接口已启用。",
      ),
    ),
    (
      "latest bridge authority contract does not match RoboBook or does not enable required physical routes",
      v(
        "最新桥接权限协议与 RoboBook 不一致，或所需的实机接口未启用。",
      ),
    ),
    (
      "deterministic simulation bridge is ready; no physical runtime supervisor is required",
      v("仿真桥接已就绪，无需启动实机连接。"),
    ),
    (
      "simulation runtime is blocked until the RoboBook is valid",
      v("需先通过 RoboBook 检查才能运行仿真。"),
    ),
    ("runtime health is healthy", v("连接状态正常。")),
    (
      "no unresolved runtime calibration blockers are pending",
      v("没有待处理的校准问题。"),
    ),
    (
      "runtime validation is current for dispatch gating",
      v("连接验证记录符合任务调度要求。"),
    ),
    (
      "runtime validation is not waiting on a resolved calibration action",
      v("校准完成后无需重新验证连接。"),
    ),
    (
      "runtime validation session is newer than the calibration resolution",
      v("校准完成后已重新验证连接。"),
    ),
    (
      "runtime calibration was resolved but needs a newer validation session before dispatch",
      v("校准已完成，调度任务前需重新验证连接。"),
    ),
    (
      "bounded MoonRobo tool capabilities are registered",
      v("已注册权限受限的 MoonRobo 工具。"),
    ),
    (
      "tool registry is missing required MoonRobo capabilities",
      v("工具注册表缺少 MoonRobo 所需的功能。"),
    ),
    ("tool registry is not persisted", v("尚未保存工具注册表。")),
    (
      "RoboBook profile and required paths are ready",
      v("RoboBook 档案与必要路径均已就绪。"),
    ),
    (
      "RoboBook profile or required paths are not ready",
      v("RoboBook 档案或必要路径尚未就绪。"),
    ),
    (
      "MoonBook has persisted task messages",
      v("MoonBook 已保存任务消息。"),
    ),
    (
      "MoonBook has no persisted task messages",
      v("MoonBook 尚未保存任务消息。"),
    ),
    (
      "MoonBook memory contains robot recall cards",
      v("MoonBook 已保存机器人记忆卡。"),
    ),
    ("MoonBook memory is not persisted", v("尚未保存 MoonBook 记忆。")),
    (
      "task execution evidence is persisted",
      v("任务执行记录已保存。"),
    ),
  ])
  obj([("diagnosticsMessages", diagnostics_messages.val)])
}
