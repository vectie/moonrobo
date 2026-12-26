<img align="right" src="assets/moonrobo.svg" width="88" height="88" alt="MoonRobo" />

# MoonRobo

[English](README.md)

> **领域产品 · 实验性硬件边界。** 完整的 MoonFlow / MoonClaw / MoonRobo 调用链路、物理执行权限及验证门禁请参见 [产品契约](docs/PRODUCT_CONTRACT.md)。

MoonRobo 是 Moon 智能体套件面向物理世界的接口层。它在数字计划与真实机器人动作之间建立可审计的执行边界：校验机器人就绪状态、施加安全与权限门禁、经由设备专属桥接执行指令，并留存遥测与验证证据。

本地控制台基于 MoonRend 渲染。G1 浏览器仿真、CPU 评测与场景转换详见 [MoonPhys 指南](src/learning_physics/MOONPHYS.md)，FP32 训练配置与认证要求见 [LunaGrad 说明](src/learning_aligned/LUNAGRAD.md)，CPU 端仿真模型拟合见 [轻量 E1 训练说明](src/learning_e1_training/README.md)。历史对比结果保留了生成它们时所用的仿真器与训练运行时记录。

MoonRobo 将机器人纳入与 MoonDesk、MoonTown、MoonBook、MoonClaw、MoonGate 一致的运行体系，同时让物理执行边界保持清晰可查。

## 核心组成

MoonRobo 围绕以下组件构建：

- **MoonBit**：核心契约、指令模型、安全模型与本地服务
- **Rabbita**：Web 操控台界面
- **Lepus**：桌面应用外壳
- **MoonBook**：持久化 `books/<book-id>` 账本、已采纳证据、记忆包、任务消息与审核队列
- **RoboBook**：建立在 MoonBook 之上的机器人领域装饰层，涵盖机器人身份、模型、标定数据、安全策略、桥接配置、运行记录、数据引用与证据摘要
- **MoonData**：机器人数据平面，管理原始采集、规范数据集、质量发现、清洗血缘、回放产物、标注与导出清单
- **桥接边车（bridge sidecars）**：面向仿真器、厂商 SDK 及 ROS 风格硬件的集成适配

首个硬件参考目标为 `../sdk` 中的本地 Noetix E1 SDK，首个界面参考来自 `../olu` 中的机器人画布工作。一月 SDK 修复与双肘部受监测试验记录在 [E1 调试发现](docs/E1_COMMISSIONING_FINDINGS.md)，只读实时镜像与隔离回归测试见 [E1 部署手册](deploy/e1/README.md)。精选 [E1 工作流](src/learning_e1_training/README.md) 借助 MoonPhys 完成仿真，借助 LunaKine 完成可移植执行器评测。E1 标量拟合属于诊断工具，物理执行器认证与肘部演示彼此独立。

## 快速开始

在仓库根目录安装一次控制台前端依赖，随后启动 MoonRobo：

```sh
npm --prefix ui/rabbita-cockpit ci
moon run cmd/main --target native -- serve
```

在浏览器中打开 [MoonRobo 控制台](http://127.0.0.1:5290/)。首次启动时会自动构建前端，并在同一地址暴露界面与 API。顶部导航涵盖 Operate、Robot、Tasks、Data 与 System 五个区域，[打包桌面应用](docs/DESKTOP_BUNDLE.md) 也会在窗口内加载同一控制台。

常用入口如下：

- 打开 **Robot → Simulator → Check console** 回放内置 T1 测试夹具，或查看 [已保存台架检查](examples/t1-console/README.md)。
- 在 **Data → Library** 查看 E1 与 T1 结果评审，在 **Data → Results** 检查 G1 失败试验记录。
- 证据归档与交接细则见 [操作员工作流指南](docs/OPERATOR_WORKFLOW.md)。
- E1 的 **Operate → Telemetry** 面板直连本地相机与头显查看器。

在 `serve` 后附加 RoboBook 路径即可打开指定工作区。完整命令列表可运行：

```sh
moon run cmd/main --target native -- help
```

## 产品边界与调用链路

MoonRobo 不承担调度器、模型运行时、持久化知识库或代理网关职责：

- **MoonTown**：管理常驻目标、排程、路由、常驻机器人智能体与全局监督。
- **MoonClaw**：管理受限智能体推理、规划、诊断与工具调用，不直接触达硬件 SDK 或桥接。
- **MoonBook**：管理持久化机器人账本、页面、附件、已采纳证据、审核队列与记忆。
- **MoonData**：管理原始与派生机器人数据，覆盖采集、数据集、回合、帧、质量报告、标注、血缘与导出清单。
- **MoonGate**：管理可观测性、套件状态、用量与运行时指标。
- **MoonLib**：维护共享 MoonSuite 文件系统契约，MoonRobo 的目录辅助函数是对 `@moonsuite` 的薄封装。
- **MoonRobo**：专注机器人接口层，包括机器人档案、数字孪生、指令意图、遥测、安全门禁、桥接协议、遥操作约束、RoboBook 装饰、MoonData 注册与操作员控制。

### 规范调用链路

```text
MoonDesk 操作员评审
  -> MoonFlow 持久化工作流与权限状态
  -> MoonClaw 通用推理与工具执行（需要推理时）
  -> 已安装的 MoonRobo 适配器操作
  -> MoonRobo 就绪状态、安全与标定门禁
  -> 受限机器人桥接执行或拒绝
  -> 遥测与验证回执
  -> MoonBook 已采纳结果与 Bookkeeper 分析
```

此前寄存在 MoonClaw 中的 `POST /v1/robot/routine/run` 路径已经废弃，不再作为产品集成边界。当前可执行入口是已安装的 MoonRobo 适配器：由 MoonDesk 与 MoonFlow 发现，在需要推理时经由 MoonClaw 通用工具运行时调用。

MoonRobo 现已发布 [`pack.json`](pack.json) 与可执行的 `moonrobo-local-v1` 适配器。跨产品数字模型集成为 `moonrobo/robot.integrate-digital-model@0.2.0`，就绪检查与受控指令入口则是独立的类型化操作。适配器会持久化每次尝试，重试前先核对未知状态的结果，且永不直接开放物理效应权限。

### 物理权限与异常恢复

任何物理动作都需要单独授予物理权限包络、当前有效的就绪证据，以及幂等或显式标记为不可重复的指令标识。当结果状态不明时，系统会先对照桥接与遥测状态核实再决定是否重试。紧急停止与人工接管始终处于智能体自主权之外。

## 核心能力

### 能力状态一览

| 能力项 | 当前状态 |
| --- | --- |
| 机器人模型、就绪检查与安全策略 | 可用 |
| 遥测、验证会话与控制台界面 | 本地可用 |
| 确定性 / 纯数字桥接路径 | 可用 |
| 可安装扩展包与 MoonFlow adapter v2 | 本地可用 |
| 适配器尝试恢复与状态对账 | 本地可用 |
| SDK E1 桥接 | 依赖兼容硬件与操作员配置 |
| 通用无人值守物理自主运行 | 明确排除 |
| 广泛硬件车队支持 | 规划中 |

### 设计驱动的数字构建与校验

MoonRobo 支持从类型化设计文件构建并独立校验全新的纯仿真挖运机器人（excavation-haul）RoboBook：

```sh
moon run cmd/main -- build-design <robot-design.json> <robobook-root> <recorded-at> <workspace-relative-source-artifact>
moon run cmd/main -- validate-design <robobook-root> <recorded-at>
```

输入的 `moonsuite.robot-design.v1` 必须声明 `digital-only` 权限与 `excavation-haul-rover` 类别，至少包含 4 个任务循环步骤、3 套机构、3 个可量化验证场景与正数限速。生成的档案包含 4 个移动关节、挖掘举升、铲斗翻转、倾卸车斗、载荷与工具传感，以及纯仿真桥接。

校验步骤会依据持久化设计重新推导档案，逐一核对 URDF 中的关节定义，拒绝身份漂移、缺失设计证据、不安全桥接配置或非数字策略。通过该门禁仅表明结构与安全满足交接给 MoonMoon 的条件，尚不足以证明任务表现或物理就绪。

控制台内的 **Design a digital robot** 工作台同样支持编辑挖运概念、保存不可变修订、构建校验数字产物并导出供 MoonMoon 使用的精确输入，详见 [数字设计工作台指南](docs/digital-design-workbench.md)。

### 闭环验证与运行时标定

首个里程碑已从只读演进到首个受控物理交接：一个基于 MoonBook 的 RoboBook 对应一个受监督的 SDK 运行时，遥测作为证据持久化，经评审的用户任务消息仅在活跃遥测确认机器人与桥接身份后，才允许派发白名单内的高层控制包络，并由专用 SDK 写入器执行最终厂商控制调用。Rabbita 同时暴露急停路由，附带时间戳回执与派发证据。任意运动、底层控制 API、学习策略直驱及自主物理闭环仍位于边界之外。

主要只读与受控闭环路由：

- `GET /api/moonrobo/readiness`：输出缺失基础设施与有序修复计划，全部项满足时才标记为 `ready`。
- `GET /api/moonrobo/loop-proof` 与 `moon run cmd/main -- loop-proof [robobook-root]`：从数字/物理映射、记忆、消息账本、尝试回执、规范闭环产物与物理反馈等维度汇总闭环完成度。
- `POST /api/moonrobo/prove-loop` 与 `POST /api/moonrobo/proof-session`：在不替智能体做策略决策的前提下推进验证并落盘记忆卡，遇到相同阻塞项反复出现时自动停止。
- `GET /api/moonrobo/live-readiness`：在进入验证会话前判断运行时校验与标定是否过关，在闭环验证完成前 `physical_execution_allowed` 始终为 `false`。
- `GET /api/moonrobo/session` 与 `POST /api/moonrobo/loop`：Rabbita 默认的 "Ask Robo" 入口，记录规范闭环产物并在当前责任方交接处暂停，无需另建聊天存储。
- `GET /api/moonrobo/executions` 与 `POST /api/moonrobo/executions/feedback`：绑定指令回执与遥测回显帧，刷新 MoonBook 记忆与执行证明报告。
- `POST /api/moonrobo/runtime-proof`：校验活跃运行时的遥测帧并写入 `runs/telemetry/runtime-proof/`。
- `POST /api/runtime/validation/session`、`GET /api/moonclaw/runtime-calibration/latest` 与 `POST /api/moonclaw/runtime-calibration/resolve`：组织重复运行时校验与标定闭环，未通过新一次校验前会阻止物理派发。

### 离线遥测与数据分析工具链

MoonRobo 内置一整套离线遥测处理命令，均在本地分析录制的数值文件，不触碰设备，也不具备硬件或安全授权：

- **CSV 浏览与窗口导出**：`moon run cmd/telemetry_csv --target native -- examples/telemetry/joints.csv 1020 1050`（见 [CSV 遥测指南](docs/offline-telemetry-csv.md)）
- **基线与候选运行对比**：`moon run cmd/telemetry_compare --target native -- examples/telemetry/baseline-run.csv examples/telemetry/candidate-run.csv --max-gap-ms 200`（见 [运行对比指南](docs/offline-run-comparison.md)）
- **二维轨迹路线分析**：`moon run cmd/telemetry_path --target native -- examples/telemetry/rover-path.csv pose.x.m pose.y.m --units m --svg`（见 [离线轨迹指南](docs/offline-trajectory.md)）
- **多源传感器合并与归一化**：[传感器合并](docs/offline-sensor-merge.md)、[显式归一化](docs/offline-telemetry-normalization.md)、[JSONL 导入](docs/offline-telemetry-jsonl.md)、[片段拼接](docs/offline-telemetry-stitch.md)
- **ROS 2 与 GNSS 数据导入**：[ROS 2 JointState](docs/offline-ros2-joint-state.md)、[ROS 2 Odometry](docs/offline-ros2-odometry.md)、[GNSS RMC](docs/offline-nmea-rmc.md)
- **事件、区间与分布分析**：[阈值片段](docs/observed-threshold-events.md)、[排除区间编辑](docs/offline-telemetry-exclusions.md)、[事件对齐对比](docs/offline-event-comparison.md)、[重复事件响应](docs/offline-event-responses.md)、[样本分布](docs/offline-telemetry-distribution.md)、[通道延迟探索](docs/offline-telemetry-lag.md)、[跟踪误差](docs/offline-tracking-error.md)
- **物理量派生与绘图**：[电功率与能耗](docs/offline-electrical-energy.md)、[周期角度解缠](docs/offline-periodic-unwrapping.md)、[关节运动估算](docs/offline-joint-motion.md)、[时序多面板绘图](docs/offline-telemetry-plot.md)、[定频重采样](docs/offline-telemetry-resampling.md)、[坐标系转换](docs/offline-coordinate-frames.md)、[平面路线对比](docs/offline-planar-comparison.md)

## 项目结构

```text
MoonRobo
├── cmd/           # CLI 与离线遥测工具入口（cmd/main、telemetry_* 等）
├── src/           # MoonBit 核心契约、安全门禁、运行时服务、物理仿真与学习模块
├── ui/            # Rabbita Web 控制台（ui/rabbita-cockpit）与桌面宿主资源
├── adapters/      # MoonFlow / MoonSuite 适配器实现
├── bridges/       # 仿真器、SDK 与硬件桥接边车
├── deploy/        # 部署手册与目标设备脚本（含 deploy/e1）
├── docs/          # 产品契约、架构设计、运行手册与离线分析文档
├── examples/      # T1 台架示例与合成遥测样例
├── pack.json      # MoonRobo 扩展包声明
└── moon.mod       # MoonBit 模块配置
```

## 验证命令

检查类型与运行仓库测试：

```sh
moon check
moon test
```

仓库测试用于验证数字契约与受限桥接行为。涉及物理发布声明时，还必须补充指定硬件、固件版本、安全配置、操作员、环境条件、遥测录包与异常路径证据。

## 关键文档导航

- [产品契约](docs/PRODUCT_CONTRACT.md)
- [系统架构](docs/ARCHITECTURE.md)
- [路线图](docs/ROADMAP.md)
- [扩展包适配器](docs/PACK_ADAPTER.md)
- [RoboBook 说明](docs/ROBOBOOK.md)
- [MoonData 说明](docs/MOONDATA.md)
- [安全模型](docs/SAFETY.md)
- [桥接协议](docs/BRIDGE_PROTOCOL.md)
- [运行时切面](docs/RUNTIME.md)
- [智能体集成](docs/AGENT_INTEGRATION.md)
- [界面规划](docs/INTERFACE_PLAN.md)
- [桌面宿主](docs/DESKTOP_HOST.md)与 [桌面打包](docs/DESKTOP_BUNDLE.md)
- [回放与仿真规划](docs/REPLAY_SIMULATION_PLAN.md)
- [操作员工作流](docs/OPERATOR_WORKFLOW.md)
- [Rabbita 控制台](ui/rabbita-cockpit/README.md)
- [完整工作区集成与验证](docs/WORKSPACE_INTEGRATION_20261119.md)
- [SuperMimic 集成设计](docs/SUPERMIMIC_INTEGRATION.md)与 [分阶段计划](docs/SUPERMIMIC_PHASE_PLAN.md)
- [G1 全参考学习对比](docs/G1_REFERENCE_LEARNING_COMPARISON.md)
