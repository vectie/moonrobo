///|
using @host {type V, v, undef, opt, call, obj, sequence}

///|
let learning_messages : Ref[V] = Ref(undef())

///|
let learning_templates : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  learning_messages.val = obj([
    ("MoonRobo — Motion & results", v("MoonRobo — 动作与结果")),
    ("MoonRobo Cockpit", v("MoonRobo 工作台")),
    ("Trial details", v("试验详情")),
    ("Inspect first trial meeting limits", v("查看首条达标轨迹")),
    ("Dashed: baseline physics", v("虚线：基线")),
    ("Solid: candidate physics", v("实线：候选")),
    ("Dotted: planned reference", v("点线：参考动作")),
    ("Candidate observation", v("候选采样")),
    ("Root height (m)", v("根部高度（m）")),
    ("Root upright Z (unitless)", v("根部直立度")),
    ("Root position error (m)", v("根部位置误差（m）")),
    ("Body position error (m)", v("身体位置误差（m）")),
    ("Root angle error (rad)", v("根部角度误差（rad）")),
    ("Experiment comparison", v("实验比较")),
    ("Original recorded trials", v("原始轨迹")),
    ("Repeat 2 s trials", v("重复 2 秒轨迹")),
    ("meets tracking limits", v("达到跟踪限值")),
    ("outside tracking limits", v("未达到跟踪限值")),
    ("Known training references", v("已知训练参考动作")),
    ("waiting for first recorded sample", v("等待首个采样")),
    ("time_limit", v("时限结束")),
    ("fall", v("跌倒")),
    ("fallen", v("跌倒")),
    ("Fresh 2 s trials", v("新采样 2 秒轨迹")),
    ("Extended 10 s trials", v("延长 10 秒轨迹")),
    (
      "Trial qualified · Full candidate qualified",
      v("本条轨迹达标 · 完整候选记录达标"),
    ),
    (
      "Trial qualified · Full candidate not qualified",
      v("本条轨迹达标 · 完整候选未达标"),
    ),
    (
      "Only the original recorded trials are registered for this candidate. Their duration does not establish longer-term stability.",
      v(
        "仅登记了原始轨迹，其时长不足以说明更长时间的稳定性。",
      ),
    ),
    (
      "Time from the restored origin. Physics stops at each trial end; the planned reference continues to its full remainder. World-model predictions are not included.",
      v(
        "时间从恢复点起算。物理轨迹在试验结束时停止，参考动作继续播放；不含世界模型预测。",
      ),
    ),
    (
      "Simulated time from reset. Lines connect recorded observations and stop when each trial ends. Reference and world-model tracks are not included in this report.",
      v(
        "时间从重置起算。曲线连接记录的采样点，并在试验结束时停止；不含参考动作或世界模型预测。",
      ),
    ),
    ("Switch to light mode", v("切换浅色模式")),
    ("Switch to dark mode", v("切换深色模式")),
    ("Use system language", v("跟随系统")),
    ("Not recorded", v("未记录")),
    (
      "Reference motion · Joint initialization",
      v("参考动作 · 关节初始化"),
    ),
    (
      "Reference motion · Feedforward initialization",
      v("参考动作 · 前馈初始化"),
    ),
    ("Joint initialization", v("关节初始化")),
    ("Feedforward initialization", v("前馈初始化")),
    ("SuperMimic · Alignment check", v("SuperMimic · 对齐验证")),
    ("SuperMimic · SMC protocol check", v("SuperMimic · SMC 协议验证")),
    ("Alignment check", v("对齐验证")),
    ("SMC protocol check", v("SMC 协议验证")),
    ("Current experiment", v("当前实验")),
    ("Loading local experiments…", v("正在读取本地实验…")),
    ("Search experiments", v("搜索实验")),
    ("Search experiments…", v("搜索实验…")),
    ("Record type", v("记录类型")),
    ("All experiments", v("全部实验")),
    ("With 3D replay", v("含 3D 回放")),
    ("Full-motion evaluation", v("完整动作评测")),
    ("With qualified candidates", v("含达标候选")),
    ("No 3D recording", v("暂无 3D 记录")),
    ("Choose a recorded experiment", v("选择含回放的实验")),
    ("Protocol check", v("协议验证")),
    (
      "No matching experiments. Try another keyword.",
      v("没有匹配的实验。试试其他关键词。"),
    ),
    (
      "Full-motion results unavailable. Refresh to retry.",
      v("完整动作结果暂不可用，请刷新重试。"),
    ),
    (
      "Loading sealed motion results…",
      v("正在读取已封存的动作结果…"),
    ),
    (
      "Per-motion results have not been exported for this experiment.",
      v("尚未导出这个实验的逐动作结果。"),
    ),
    ("Failed", v("终止失败")),
    ("Mean normalized return", v("平均归一化回报")),
    ("Completed", v("完整完成")),
    ("Search motions", v("搜索动作")),
    ("Motion name", v("动作名称")),
    ("Motion category", v("动作类别")),
    ("All categories", v("全部类别")),
    ("Data source", v("数据来源")),
    ("Download full evaluation JSON", v("下载完整评测 JSON")),
    ("No termination triggered", v("未触发终止")),
    ("Normalized return", v("归一化回报")),
    ("Joint error", v("关节误差")),
    ("Body position error", v("身体位置误差")),
    ("Root position error", v("根部位置误差")),
    ("Root orientation error", v("根部角度误差")),
    ("No matching motions.", v("没有匹配的动作。")),
    ("Connecting to local experiments…", v("正在连接本地实验…")),
    (
      "Experiment service unavailable. Open recordings remain available; refresh to retry.",
      v(
        "实验服务暂不可用。已打开的回放可继续查看，点击刷新重试。",
      ),
    ),
    ("Replay details", v("回放详情")),
    ("Playing", v("正在播放")),
    ("Pose offset", v("姿态偏移")),
    ("Joint oscillation", v("关节摆动")),
    ("Recorded robot pose viewport", v("动作回放视图")),
    (
      "Experiment 3D replay. Drag to orbit, scroll to zoom, and use arrow keys to pan the camera.",
      v(
        "3D 动作回放。拖动旋转，滚动缩放，方向键平移视角。",
      ),
    ),
    (
      "Drag or click the timeline; use arrow keys or the sample buttons for precise steps. Seeking pauses playback.",
      v(
        "拖动时间轴定位，方向键逐帧移动。定位时会暂停播放。",
      ),
    ),
    (
      "Drag the view to orbit; scroll to zoom. Recorded positions and rotations are interpolated between samples. A finished physics track holds its final recorded pose while the reference may continue.",
      v(
        "拖动旋转视角，滚动缩放。采样间使用插值；仿真结束后保留末帧，参考动作可继续播放。",
      ),
    ),
    ("Motion tracks", v("动作轨迹")),
    ("hidden", v("已隐藏")),
    ("Open replay to load experiments", v("打开回放以读取实验")),
    (
      "Open replay to load registered experiments.",
      v("打开回放以读取已登记实验。"),
    ),
    ("Results source", v("结果来源")),
    ("Local results", v("本地结果")),
    ("Paper reference", v("论文参考")),
    ("Workbench", v("工作台")),
    ("Result views", v("结果视图")),
    ("Overview", v("概览")),
    ("Motions & failures", v("动作与失败")),
    ("Experiment library", v("实验库")),
    ("Method & sources", v("方法与来源")),
    ("Loading local results…", v("正在读取本地结果…")),
    ("Skip to content", v("跳至内容")),
    ("Let motion", v("让动作，")),
    ("speak for itself.", v("自己说话。")),
    (
      "Explore recorded motion, compare results, and choose the next step.",
      v("从真实记录出发。看动作，比较结果，找到下一步。"),
    ),
    ("Play recording", v("播放记录")),
    ("Download all results", v("下载完整结果")),
    ("Read-only smoke verified", v("只读 smoke 已验证")),
    ("No training started in this check", v("本轮未启动训练")),
    ("Local results overview", v("本地结果概览")),
    ("Compare in the same frame.", v("在同一帧，看见差别。")),
    ("Existing experiments · 3D replay", v("已有实验 · 3D 回放")),
    (
      "Reference and physics recordings play together. These registered initialization experiments are separate from the 40-motion smoke evaluation below.",
      v(
        "参考动作与物理记录同步播放。此处为已登记的初始化实验，与下方 40 动作 smoke 评测分开。",
      ),
    ),
    ("Existing experiment replay", v("已有实验回放")),
    ("Compute, as recorded.", v("计算量，按实际记录。")),
    ("Historical CPU smoke", v("历史 CPU smoke")),
    ("Compute scope", v("计算口径")),
    (
      "These values come from two sealed CPU smoke iterations. This check only rereads and validates data. Historical timings exclude the full-motion evaluation and do not imply the paper’s GPU speedup.",
      v(
        "这些数值来自已封存的两轮 CPU smoke。本轮只重读和校验数据；历史耗时不包括完整动作评测，也不能转换成论文的 GPU 加速比。",
      ),
    ),
    ("Every result has a status.", v("每一项，都有明确状态。")),
    ("View sources", v("查看来源")),
    ("Failures stay in the record.", v("失败也完整保留。")),
    (
      "Full-protocol evaluation of 40 LAFAN1 motions. Every motion starts at its first frame; early terminations still use the full duration for normalization.",
      v(
        "40 条 LAFAN1 动作的完整协议评测。全部从首帧执行，提前终止仍使用完整动作时长归一化。",
      ),
    ),
    ("Evaluation record", v("评测记录")),
    ("Failures by motion category", v("动作类别失败统计")),
    ("Find motion", v("查找动作")),
    ("e.g. walk, dance", v("例如 walk、dance")),
    ("Category", v("类别")),
    ("Download evaluation", v("下载评测")),
    ("Per-motion results", v("逐动作结果")),
    ("Motion", v("动作")),
    ("Executed / planned", v("执行 / 计划")),
    (
      "No full-body poses or world-model predictions are registered for this evaluation. Summary metrics cannot reconstruct a 3D recording.",
      v(
        "此评测没有登记全身姿态或世界模型预测轨迹，无法从汇总指标还原 3D 动作。",
      ),
    ),
    ("All experiments in one place.", v("所有实验，一处查看。")),
    (
      "Reads the local service, with an exported snapshot available offline. Individual passing records and full-experiment qualification are shown separately.",
      v(
        "读取当前本地服务；服务离线时可查看导出快照。单次达标与完整实验达标分开显示。",
      ),
    ),
    ("Find experiment", v("查找实验")),
    ("Name or keyword", v("名称或关键词")),
    ("All", v("全部")),
    ("Has 3D replay", v("有 3D 回放")),
    ("Has qualified candidates", v("有达标候选")),
    ("From results to evidence.", v("从记录，回到依据。")),
    ("Collect", v("采集")),
    (
      "The simulator records state transitions.",
      v("仿真器记录真实状态转移。"),
    ),
    ("Fit", v("拟合")),
    (
      "The world model learns 8-step state changes.",
      v("世界模型学习 8 步状态变化。"),
    ),
    ("Imagine", v("想象")),
    (
      "32-step rollouts update policy and value.",
      v("32 步展开，更新策略与价值。"),
    ),
    (
      "This describes the existing experiments. This smoke check only reads data, checks integrity, and verifies UI workflows.",
      v(
        "上图说明已有实验的方法。本轮 smoke 只执行读取、完整性校验与网页工作流验证。",
      ),
    ),
    ("Current smoke check", v("本轮 smoke")),
    ("Published reference results", v("原站结果对照")),
    (
      "These are the authors’ public SuperMimic results using 129,514 BONES-SEED motions. They are not directly comparable to the local 40-motion LAFAN1 evaluation.",
      v(
        "下列为 SuperMimic 作者公开结果；使用 129,514 条 BONES-SEED 动作，与本地 40 条 LAFAN1 评测不可直接横比。",
      ),
    ),
    ("Published configuration", v("公开配置")),
    ("Training time", v("训练时间")),
    ("Failed motions", v("失败动作")),
    ("7 days", v("7 天")),
    ("3 hours", v("3 小时")),
    ("9.8 hours", v("9.8 小时")),
    ("Browse all published results", v("浏览原站全部结果")),
    ("Paper", v("论文")),
    ("Historical training report", v("历史训练报告")),
    ("Full evidence package", v("完整证据包")),
    ("Source & integrity", v("来源与完整性")),
    ("SuperMimic · Author website", v("SuperMimic · 作者原站")),
    (
      "Public results and interactions loaded directly from the authors’ site. These are separate from local results.",
      v(
        "原站公开结果与交互，直接载入。不是本地训练结果。",
      ),
    ),
    ("Open separately", v("独立打开")),
    (
      "All public results from SuperMimic",
      v("SuperMimic 原站全部公开结果"),
    ),
    (
      "Traceable records · Simulation evidence",
      v("记录可追溯 · 仅仿真证据"),
    ),
    ("Back to workbench", v("返回工作台")),
    ("Close details", v("关闭详情")),
    ("Protocol complete", v("评测协议完整")),
    ("Evaluation incomplete", v("评测未完成")),
    ("No training termination triggered", v("未触发训练终止")),
    ("Executed duration", v("执行时长")),
    ("Planned duration", v("完整计划时长")),
    ("Full record", v("完整记录")),
    (
      "Full-motion evaluation · Separate protocol",
      v("完整动作评测 · 独立协议"),
    ),
    ("Contains passing records", v("含达标记录")),
    ("Method check", v("方法验证")),
    ("View results", v("查看结果")),
    ("No matching experiments.", v("没有匹配的实验。")),
    (
      "Simulation records · No physical execution authorization",
      v("仿真记录 · 不授予实机执行权限"),
    ),
    ("Mean survival", v("平均存活")),
    ("View trajectories in workbench", v("在工作台查看轨迹")),
    (
      "This export does not include per-motion results for this protocol.",
      v("本次导出未包含此协议的逐动作结果。"),
    ),
    ("Source record", v("来源记录")),
    (
      "Run the results-page smoke check to generate the local result package.",
      v("请先运行结果页 smoke，生成本地结果包。"),
    ),
    (
      "Local experiment records · Read-only validation",
      v("本地实验记录 · 只读验证"),
    ),
    ("Registered experiments", v("已登记实验")),
    ("Full-protocol smoke evaluation", v("完整协议 smoke 评测")),
    ("Read-only checks passed", v("本轮只读检查通过")),
    ("Historical smoke wall time", v("历史短测墙钟时间")),
    ("Physics transitions", v("仿真转移")),
    ("Imagined transitions", v("想象转移")),
    ("Historical smoke iterations", v("历史 smoke 迭代")),
    ("Compute & cost", v("计算量与成本")),
    ("Partially recorded", v("部分记录")),
    (
      "CPU smoke counters are available; paper-scale convergence curves are not.",
      v("CPU smoke 计数可查；没有论文规模收敛曲线。"),
    ),
    ("Interactive motion replay", v("交互式动作回放")),
    (
      "Reference motions and physics poses from two initialization experiments.",
      v("两组初始化实验的参考动作与物理姿态。"),
    ),
    ("World-model prediction", v("世界模型预测")),
    ("Not registered", v("未登记")),
    (
      "No synchronized prediction poses; reference motion is not used as a substitute.",
      v("没有同步预测姿态；不以参考动作替代。"),
    ),
    ("Data scale & gradient efficiency", v("数据规模与梯度效率")),
    ("Not run", v("未运行")),
    (
      "Data scaling, throughput, and PPO-WM comparisons have not been run.",
      v("未运行数据扩展、吞吐或 PPO-WM 对照。"),
    ),
    ("Hardware & zero-shot transfer", v("实机与零样本迁移")),
    (
      "No hardware actions were started; no physical success is claimed.",
      v("没有启动实机动作，也不提供实机成功声明。"),
    ),
    ("Local service response", v("本地服务响应")),
    ("Read-only workbench", v("工作台只读模式")),
    ("Complete experiment registry", v("完整实验目录")),
    ("Sealed evaluation & SHA-256 check", v("封存评测与 SHA-256 校验")),
    ("Result package unavailable", v("结果包暂不可用")),
    ("experiments", v("个")),
    ("motions", v("条")),
    ("checks", v("项")),
    ("RECORDED MOTION", v("动作记录")),
    ("COMPUTE", v("计算量")),
    ("RESULT COVERAGE", v("结果范围")),
    ("FULL-MOTION EVALUATION", v("完整动作评测")),
    ("EXPERIMENT LIBRARY", v("实验库")),
    ("METHOD & EVIDENCE", v("方法与来源")),
    ("MOONROBO / MOTION LEARNING", v("MOONROBO / 动作学习")),
    ("MoonRobo / Results", v("MoonRobo / 结果")),
    ("View recorded G1 motion", v("查看真实 G1 动作回放")),
    (
      "Actual replay of a registered G1 simulation recording",
      v("已登记 G1 仿真记录的实际回放画面"),
    ),
  ])
  learning_templates.val = call(
    sequence([
      sequence([v("evaluation seed {seed}"), v("评测种子 {seed}")]),
      sequence([v("reference origin {time} s"), v("参考起点 {time} 秒")]),
      sequence([v("requested {time} s"), v("计划时长 {time} 秒")]),
      sequence([v("clips {time} s"), v("动作时长 {time} 秒")]),
      sequence([v("origins {times} s"), v("起点 {times} 秒")]),
      sequence([
        v(
          "remaining durations {times} s. Qualification includes each trial's joint, body and root tracking limits.",
        ),
        v(
          "剩余时长 {times} 秒。每条轨迹需满足关节、身体与根部跟踪限值。",
        ),
      ]),
      sequence([
        v("ended at {time}; final pose held ({reason})"),
        v("结束于 {time}；保留末帧（{reason}）"),
      ]),
      sequence([
        v("ended at {time}; final pose held"),
        v("结束于 {time}；保留末帧"),
      ]),
      sequence([
        v("Inspect {experiment} training seed {seed} trials"),
        v("查看 {experiment} 种子 {seed} 的轨迹"),
      ]),
      sequence([v("Candidate {seed} · Trials"), v("候选 {seed} · 轨迹")]),
      sequence([
        v("{count} trials · {falls} ended in falls"),
        v("{count} 条试验 · {falls} 条因跌倒终止"),
      ]),
      sequence([
        v("{pass} / {total} trials qualified · Full candidate qualified"),
        v("{pass} / {total} 条轨迹达标 · 完整候选记录达标"),
      ]),
      sequence([
        v("{pass} / {total} trials qualified · Full candidate not qualified"),
        v("{pass} / {total} 条轨迹达标 · 完整候选未达标"),
      ]),
      sequence([
        v("Trial not qualified · {count} tracking limits unmet"),
        v("本条轨迹未达标 · {count} 项未满足跟踪限值"),
      ]),
      sequence([
        v("Original {duration} s trials"),
        v("原始 {duration} 秒轨迹"),
      ]),
      sequence([
        v("Reference remainders ({durations} s)"),
        v("参考剩余时长（{durations} 秒）"),
      ]),
      sequence([
        v("Loading {experiment}, training seed {seed}…"),
        v("正在读取 {experiment}，种子 {seed}…"),
      ]),
      sequence([
        v("{metric} by simulated time; dashed baseline and solid candidate"),
        v("{metric} 随仿真时间变化；虚线为基线，实线为候选"),
      ]),
      sequence([v("{count} records qualified"), v("{count} 个记录达标")]),
      sequence([v("View results for {id}"), v("查看 {id} 的结果")]),
      sequence([v("View details for {id}"), v("查看 {id} 的详情")]),
      sequence([
        v("{shown} / {total} motions"),
        v("{shown} / {total} 条动作"),
      ]),
      sequence([
        v("Sealed results · {date} · Read-only smoke"),
        v("封存结果 · {date} · 本次只读 smoke"),
      ]),
      sequence([
        v(
          "Local service connected · {count} experiments · {replays} with 3D replay",
        ),
        v(
          "本地服务已连接 · {count} 个实验 · {replays} 个含 3D 回放",
        ),
      ]),
      sequence([
        v("Local service connected · {count} experiments"),
        v("本地服务已连接 · {count} 个实验"),
      ]),
      sequence([v("Paused at {time}."), v("已暂停 · {time}")]),
      sequence([v("Replay finished at {time}."), v("回放结束 · {time}")]),
      sequence([
        v("Physics ended at {time} · Holding final pose"),
        v("仿真结束于 {time} · 保留末帧"),
      ]),
      sequence([
        v("Reference ended at {time} · Holding final pose"),
        v("参考结束于 {time} · 保留末帧"),
      ]),
      sequence([
        v("{count} experiments · Exported snapshot"),
        v("{count} 个实验 · 导出快照"),
      ]),
      sequence([
        v(
          "Service unavailable · Showing {count} experiments exported on {date}",
        ),
        v("服务暂不可用 · 显示 {date} 导出的 {count} 个实验"),
      ]),
      sequence([
        v("{count} candidates · {passing} records qualified"),
        v("{count} 个候选 · {passing} 个记录达标"),
      ]),
      sequence([
        v("{failed} / {total} terminated; per-motion errors retained."),
        v("{failed} / {total} 终止失败，保留逐动作误差。"),
      ]),
      sequence([
        v("SuperMimic website · Viewed {date}"),
        v("SuperMimic 原站 · {date} 查看"),
      ]),
      sequence([v("3D replay: {id}"), v("3D 回放： {id}")]),
    ]),
    "map",
    [
      v((arg_0 : V) => {
        let group_13496 : V = arg_0
        let source : V = opt(group_13496, "0")
        let target : V = opt(group_13496, "1")
        obj([("source", source), ("target", target)])
      }),
    ],
  )
  obj([
    ("learningMessages", learning_messages.val),
    ("learningTemplates", learning_templates.val),
  ])
}
