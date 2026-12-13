///|
using @host {type V, v, undef, obj}

///|
let telemetry_messages : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  telemetry_messages.val = obj([
    (
      "Historical telemetry · offline inspection",
      v("历史遥测 · 离线查看"),
    ),
    (
      "Choose a moonrobo.telemetry-plot.v1 JSON file exported by telemetry_plot. It stays on this device.",
      v(
        "选择由 telemetry_plot 导出的 moonrobo.telemetry-plot.v1 JSON 文件。文件只在本机读取。",
      ),
    ),
    (
      "Local projection (2 MiB maximum)",
      v("本地投影文件（最大 2 MiB）"),
    ),
    ("Choose a local projection.", v("请选择本地投影文件。")),
    ("Reading local projection…", v("正在读取本地投影文件…")),
    ("Primary channel", v("主通道")),
    ("Compare channel", v("对比通道")),
    ("None (single channel)", v("无（单通道）")),
    ("Recorded window start (ms)", v("起始时间（毫秒）")),
    ("Recorded window end (ms)", v("结束时间（毫秒）")),
    ("Apply window", v("应用时间范围")),
    ("Full projection", v("全部记录")),
    (
      "Amber bands mark gaps. Channels share a cursor and time range. Each plot has its own scale and units.",
      v(
        "琥珀色区域表示缺失数据。各通道共用游标和时间范围，纵轴刻度与单位各自独立。",
      ),
    ),
    ("Previous observation", v("上一条观测")),
    ("Next observation", v("下一条观测")),
    ("Observation position", v("观测位置")),
    ("Exact recorded timestamp (ms)", v("精确时间戳（毫秒）")),
    ("Find exact observation", v("精确查找")),
    ("Pin current observation as reference", v("将当前观测设为参考")),
    ("Clear reference", v("清除参考")),
    (
      "Purple marks the reference and gold marks the current observation. Differences use the two endpoints only.",
      v(
        "紫线标记参考观测，金线标记当前观测。差值仅根据两个端点计算。",
      ),
    ),
    (
      "No observations in this window. Widen the window or choose Full projection.",
      v(
        "此时间范围内没有观测数据。请扩大范围或选择「全部记录」。",
      ),
    ),
    (
      "No exact observation at this timestamp in the current window.",
      v("当前范围内没有与该时间戳完全匹配的观测。"),
    ),
    (
      "Exact recorded observation selected.",
      v("已选中与该时间戳匹配的观测。"),
    ),
    (
      "Recorded milliseconds must be exact nonnegative Int64 strings.",
      v("记录时间须为非负的 Int64 毫秒整数字符串。"),
    ),
    (
      "Window start must not exceed end.",
      v("起始时间不能晚于结束时间。"),
    ),
    (
      "Choose a file no larger than 2 MiB.",
      v("请选择不超过 2 MiB 的文件。"),
    ),
    (
      "Choose a telemetry-plot JSON projection no larger than 2 MiB.",
      v("请选择不超过 2 MiB 的遥测投影 JSON 文件。"),
    ),
    (
      "Choose valid telemetry-plot JSON, not CSV or a raw recording.",
      v(
        "请选择有效的遥测投影 JSON 文件。此处不支持 CSV 或原始记录。",
      ),
    ),
    (
      "Expected moonrobo.telemetry-plot.v1 with recorded milliseconds.",
      v(
        "请选择包含原始毫秒时间戳的 moonrobo.telemetry-plot.v1 文件。",
      ),
    ),
    (
      "Projection exceeds supported bounds (1–16 channels, 1–10000 observations) or has invalid selection metadata.",
      v(
        "投影文件的范围信息无效，或超出支持范围（1–16 个通道，1–10000 条观测）。",
      ),
    ),
    (
      "Invalid or duplicate channel summary.",
      v("通道摘要无效或重复。"),
    ),
    ("Invalid observation.", v("观测数据无效。")),
    (
      "Observation order, source position, connection, segment or values are inconsistent.",
      v("观测顺序、原始位置、连接、分段或数值不一致。"),
    ),
    ("Gap summary is inconsistent.", v("缺失区间与摘要不一致。")),
    (
      "Channel range does not match observations.",
      v("通道范围与观测值不符。"),
    ),
  ])
  obj([("telemetryMessages", telemetry_messages.val)])
}
