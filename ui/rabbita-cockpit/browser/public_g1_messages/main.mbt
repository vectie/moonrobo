///|
using @host {type V, v, undef, obj}

///|
let g1_messages : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  g1_messages.val = obj([
    (
      "Archived G1 example · Recorded results only",
      v("已归档的 G1 示例 · 仅含评测记录"),
    ),
    ("Experiment type", v("实验类型")),
    ("Review results", v("查看评测结果")),
    ("G1 demo", v("G1 演示")),
    ("E1 demo", v("E1 演示")),
    ("G1 · 14,000 rounds", v("G1 · 14,000 轮实测")),
    ("Noetix E1 · Retrained 36/40", v("Noetix E1 · 重训 36/40")),
    (
      "The requested experiment is unavailable in this RoboBook. Choose an experiment or refresh.",
      v(
        "当前 RoboBook 中找不到该实验。请选择其他实验或刷新。",
      ),
    ),
    (
      "This experiment no longer lists the saved candidate. Choose another experiment.",
      v("该实验中已找不到保存的候选。请选择其他实验。"),
    ),
    (
      "The saved trial or sample has changed or is missing. Choose a candidate to inspect its current trials.",
      v(
        "保存的试验或采样已变更或缺失。请选择候选查看当前试验。",
      ),
    ),
    (
      "This experiment no longer has the saved 3D recording. Choose another experiment.",
      v(
        "该实验中已找不到保存的 3D 回放。请选择其他实验。",
      ),
    ),
    (
      "The saved recording or time is unavailable. Choose a recorded action to start again.",
      v(
        "保存的回放或时间点不可用。请选择已录制的动作重新查看。",
      ),
    ),
  ])
  obj([("g1Messages", g1_messages.val)])
}
