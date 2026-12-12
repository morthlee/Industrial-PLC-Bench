## R01 交付与接口

编写 IEC 61131-3 ST 功能块 DUT。仅提交完整 ST，注释使用 (* ... *)，不包含 PROGRAM、CONFIGURATION、内联 C 或厂商专有语法。内部存储和控制结构可自行选择，标识符不得与 IEC 类型、内置函数产生大小写不敏感重名。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、ClampOpen、ClampClosed、FixtureMatched、TerminalHeld、AxisHome、AxisStopped、DriveReady、DriveAlarm、ForceModeReady、CalibrationValid、TareValid。DINT 输入 CycleMs，单位 ms。REAL 输入 ForceN，单位 N；PullMm，单位 mm。

BOOL 输出：Busy、CycleDone、Fault、ClampCloseCmd、ClampOpenCmd、LoadRampCmd、LoadHoldCmd、UnloadCmd、ReturnCmd、AbortCmd、QualityOK、QualityNOK。DINT 输出：StateCode、FaultCode、GoodCount、RejectCount。REAL 输出：TargetForceN。

## R02 设备分工与工艺背景

本任务基于线束端子非破坏性拉力保持试验的工程仿真案例衍生，非独立采集的现场需求。设备工艺流程为：端子支承及线材装夹 → 低力预拉 → 升至验证载荷 → 力带内保持 → 受控卸载 → 无载回程 → 松夹与合格/隔离分流。

专用运动控制器负责轴向移动、力控闭环及内部保护，PLC 负责夹具监督、工艺阶段管理及请求/应答握手。SafetyOK 来自独立保护系统，本任务不实现安全控制器。机械保持、独立联锁及驱动内部闭环由外部系统承担，本任务只评价规定的接口轨迹。

## R03 初值与扫描语义

新实例从等待阶段（StateCode 0）开始，故障码和计数为零。公开 HMI 码固定为：等待 0、夹紧 10、预拉 20、升载 30、保持 40、卸载 50、回程 60、松夹分流 70、合格完成 90、隔离完成 91、锁存故障 999。

每次调用最多推进一个正常工序，所有动作和状态输出反映本次调用结束时的阶段。新进入工序的调用不计入该工序后续等待时间；从下一次调用累计 CycleMs。等待、完成和故障没有工序超时。内部变量名称、计时和边沿存储方式不属于公开接口。

## R04 新周期启动

只在等待阶段接受新的 StartCmd 上升沿，同时要求 AutoMode、WorkpiecePresent、TerminalHeld、ClampOpen、AxisHome、AxisStopped 成立，ClampClosed 不成立，且 ForceN 在 -1.0 到 1.0 N 之间（含边界）。未满足条件的启动不排队，持续按住不重复触发；在故障或恢复中按住的启动也必须释放后再按才能开始。

## R05 夹紧与预拉

接受周期后进入夹紧阶段，收到 ClampClosed 且 TerminalHeld、WorkpiecePresent、AxisHome、AxisStopped 成立且 ForceN ≤ 1.0 N 时，进入预拉阶段。夹紧阶段等待 5000 ms 超时锁存故障码 110。

预拉阶段目标是将力升至 8.0–12.0 N 区间。若 ForceN > 12.0 N 或 PullMm ≥ 5.0 mm，直接判定不合格进入隔离完成阶段。若 ForceN 在 8.0–12.0 N 之间（含边界），记录“预拉成功”历史标志，进入升载阶段。预拉阶段等待 5000 ms 超时锁存故障码 120。

## R06 升载与保持

升载阶段目标是将力升至 38.0–42.0 N 验证载荷区间。若 ForceN < 5.0 N、ForceN > 42.0 N 或 PullMm ≥ 5.0 mm，直接判定不合格进入隔离完成阶段。若 ForceN 在 38.0–42.0 N 之间（含边界），进入保持阶段。升载阶段等待 5000 ms 超时锁存故障码 130。

保持阶段要求力稳定在 38.0–42.0 N 区间。若 ForceN < 38.0 N、ForceN > 42.0 N 或 PullMm ≥ 5.0 mm，直接判定不合格进入隔离完成阶段。保持阶段累计等待 500 ms 后，记录“保持通过”历史标志，进入卸载阶段。保持阶段等待 5000 ms 超时锁存故障码 140。

## R07 卸载与回程

卸载阶段要求力降至 -1.0 到 1.0 N 之间（含边界）且 AxisStopped 成立，进入回程阶段。卸载阶段等待 5000 ms 超时锁存故障码 150。

回程阶段要求 AxisHome、AxisStopped 成立且 ForceN 在 -1.0 到 1.0 N 之间（含边界），进入松夹分流阶段。回程阶段等待 5000 ms 超时锁存故障码 160。

## R08 松夹分流与完成

松夹分流阶段根据历史标志决定去向：若“预拉成功”和“保持通过”两个历史标志均成立，且收到 ClampOpen 确认，进入合格完成阶段（StateCode 90），GoodCount 增加一次。若仅收到 ClampOpen 确认但历史标志不全，进入隔离完成阶段（StateCode 91），RejectCount 增加一次。松夹分流阶段等待 5000 ms 超时锁存故障码 170。

合格完成和隔离完成阶段均需 CycleAck 且 WorkpiecePresent 为假才回等待阶段；确认调用不同时接受新周期。计数不因确认或故障复位清零。

## R09 工艺指令与输出

TargetForceN 在预拉阶段为 10.0 N，在升载和保持阶段为 40.0 N，其余阶段为 0.0 N。

ClampCloseCmd 在夹紧、预拉、升载、保持、卸载、回程阶段为真；ClampOpenCmd 仅在松夹分流阶段且 AxisHome、AxisStopped 成立、ForceN 在 -1.0 到 1.0 N 之间时发出。LoadRampCmd 在预拉阶段（ForceN < 10.0 N）和升载阶段（ForceN < 40.0 N）且 ClampClosed、TerminalHeld、ForceModeReady 成立时发出。LoadHoldCmd 在保持阶段且 ClampClosed、TerminalHeld、ForceModeReady 成立时发出。UnloadCmd 在卸载阶段且 ClampClosed、TerminalHeld 成立时发出。ReturnCmd 在回程阶段且 ClampClosed、TerminalHeld 成立、ForceN 在 -1.0 到 1.0 N 之间时发出。AbortCmd 仅在锁存故障时为真。未要求的 BOOL 动作每次都写 FALSE，不能保留旧命令。

## R10 全局诊断顺序

若调用开始时还未处于锁存故障，按调用开始时的阶段和当前采样输入依次检查，第一项成立即锁存，当前扫描不再正常推进：

1. SafetyOK 为假：1。
2. 周期工序执行中 StopCmd 为真：2；等待或完成不触发此项。
3. 周期工序执行中 AutoMode 为假：3；等待或完成不触发此项。
4. CycleMs 不在 1–100 ms（含边界）：4。
5. ForceN 为 NaN 或正负无穷：900。
6. PullMm 为 NaN 或正负无穷：901。
7. DriveReady 为假、DriveAlarm 为真或 ForceModeReady 为假：5。
8. CalibrationValid 为假、TareValid 为假或 FixtureMatched 为假：6。
9. ClampClosed 与 ClampOpen 同时为真：10。
10. 预拉、升载、保持、卸载、回程期间 ClampClosed 为假：11。
11. 夹紧、预拉、升载、保持、卸载、回程期间 TerminalHeld 为假或 WorkpiecePresent 为假：12。
12. AxisHome 为真且 PullMm > 0.1 mm：13。
13. ForceN < -1.0 N、ForceN > 80.0 N、PullMm < -0.1 mm 或 PullMm > 6.0 mm：14。
14. 回程、松夹分流期间 ForceN < -1.0 N 或 ForceN > 1.0 N：15。

## R11 故障保持

保持首个 FaultCode，后续诊断不覆盖。故障中 AbortCmd 为真，夹紧、松夹和加工请求输出为假，速度及进给指令为零；不由 PLC 发起自动退丝、松夹或重新加工。发生新故障的同一次调用，即使 ResetCmd 同时为真也不能立刻清除该故障。

## R12 外部恢复

只在调用开始已经处于锁存故障时接受人工复位。ResetCmd 必须成立，并且以下条件必须全部按所列逻辑满足：（（SafetyOK成立，并且DriveReady成立，并且DriveAlarm不成立，并且ForceModeReady成立，并且CalibrationValid成立，并且TareValid成立，并且FixtureMatched成立，并且ClampOpen成立，并且ClampClosed不成立，并且AxisHome成立，并且AxisStopped成立，并且ForceN不小于-1.0，并且ForceN不大于1.0，并且PullMm不小于-0.1，并且PullMm不大于0.1），并且ForceN为有限 binary32 数，并且PullMm为有限 binary32 数）。满足时清除故障码，返回 已校准和去皮，匹配端子夹具准备（HMI 0）。不额外增加其他输入条件；条件不满足则保持原故障。

有效复位将本周期的事件历史恢复为尚未发生，本批计量值和进度记录恢复为零；累计 GoodCount、RejectCount 保留。本次恢复调用不再处理正常工序或新启动，启动沿仍被观察并消耗。后续非故障调用重新按全局诊断规则检查，非法周期或测量输入不因前次成功恢复而永久豁免。

## R13 状态、数值和互锁约定

Busy 只表示上述六个周期工序；CycleDone 只在完成；Fault 只在锁存故障；FaultCode 在无故障时为零。StateCode、计数及全部输出每次完整更新。

REAL 使用 IEEE 754 binary32，按最近值、偶数舍入；包含 NaN、正负无穷、正负零及次正规数，不用 LREAL 或快速浮点替代。DINT 按有符号 32 位模运算。夹紧与松夹不得同时请求；LoadRampCmd 必须有夹紧和工件在位；松夹必须有刀具回位且加工非 Busy。

## R98 扫描与边界的共同约定

新实例从等待阶段开始，故障码、累计计数和本批数值记录为零，本周期事件历史均为尚未发生。每个调用只使用一次采样输入。开始时已故障则只处理所列恢复条件；否则先按故障列表的先后顺序锁存第一个全局诊断，命中时不再正常推进。未发生全局故障才处理正常工艺，正常完成反馈或已规定的质量判定优先于同阶段等待超时；一调用最多接受一个工艺阶段规则。

各项时限在累计等待达到或超过门槛时成立，恰好相等也属于到期；不能把“超过”理解为必须再多等一个扫描。进入阶段的扫描不计入新阶段等待，从下一调用开始累加 CycleMs；没有阶段变化的事件确认不清等待时间。各阶段不得串用计时。所有输出在调用末尾按已接受事件和同一采样输入完整更新。

每个扫描都观察启动沿，包括故障和恢复扫描。未被接受的启动不排队，保持按下不能在恢复后自行开始。新故障不能在同一扫描被复位；完成交接和新启动也不能合并为同一调用。累计合格/拒收计数仅在相应完成阶段被新进入时加一，交接及人工复位不清零。REAL 阈值按 binary32 最近偶数舍入解释，DINT 运算遵循有符号32位模语义。
