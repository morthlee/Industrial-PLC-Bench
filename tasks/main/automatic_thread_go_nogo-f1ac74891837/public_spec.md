# 螺纹通止规自动检验单元：公开工艺需求

## R01 交付与接口

编写 IEC 61131-3 ST 功能块 DUT。仅提交完整 ST，注释使用 (* ... *)，不包含 PROGRAM、CONFIGURATION、内联 C 或厂商专有语法。内部存储、阶段表示和控制结构可自行选择，标识符不得与 IEC 类型、内置函数产生大小写不敏感重名。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、AirOK、ClampClosed、ClampOpen、GaugeEnabled、GaugeReady、GaugeBusy、GaugeDone、GaugeHome、GaugeStopped、GaugeAlarm、FullDepth、TorqueLimitReached、SelectorEnabled、SelectorBusy、SelectorDone、SelectorLocked、SelectorAlarm、MasterValid。

DINT 输入：CycleMs（单位 ms）、SelectedGauge、ActiveGauge。

REAL 输入：PenetrationMm（单位 mm）、EngagementTurns（单位 圈）、PeakTorqueNm（单位 N·m）。

DINT 输出：StateCode、FaultCode、GoodCount、RejectCount、SelectRequest、GaugeRequest。

BOOL 输出：Busy、CycleDone、Fault、ClampCloseCmd、ClampOpenCmd、SelectExecute、SelectAck、SelectAbort、GaugeExecute、GaugeAck、GaugeAbort、QualityOK、QualityNOK。

## R02 设备分工与工艺背景

本单元用于已加工螺纹件的通止规自动检验。工艺流程为：定位夹紧工件 → 选择通规并锁定 → 低扭矩旋入通规并自动旋出 → 检查有效深度与扭矩 → 若合格则选择止规 → 检查限制扭矩下旋入圈数并自动旋出 → 确认量规退出/停止 → 松夹并按结果分流。不合格工件不自动重攻或强行旋入。

专用运动控制器负责量规的旋入、旋出、选择机构的动作及内部保护。PLC 负责夹具监督、选择机构与量规控制器的请求/应答握手、质量判定及状态输出。GaugeExecute 是等待接收期间保持的请求电平，GaugeBusy 表示控制器接收并执行，GaugeDone 表示加工完成，GaugeHome 表示量规回到安全位置，GaugeStopped 表示驱动停止。SelectExecute 是选择机构的请求电平，SelectorBusy 表示选择机构动作中，SelectorDone 表示选择完成，SelectorLocked 表示选择机构锁定。夹具失电时机械保持，松夹需要独立命令；SafetyOK 来自独立保护系统，本任务不实现安全控制器。

## R03 初值与扫描语义

新实例从等待阶段（StateCode 0）开始，故障码和计数为零。公开 HMI 状态码固定为：等待 0、夹紧 10、选择通规等待接收 20、确认通规选位 21、应答通规选择 22、请求通规旋入 30、等待通规完成 31、确认通规退出 32、应答通规结果 33、通规结果分流 34、选择止规等待接收 40、确认止规选位 41、应答止规选择 42、请求止规旋入 50、等待止规完成 51、确认止规退出 52、应答止规结果 53、止规结果分流 54、松夹 80、合格完成 90、不合格隔离 91、锁存故障 999。

每次调用最多推进一个正常工序，所有动作和状态输出反映本次调用结束时的阶段。新进入工序的调用不计入该工序后续等待时间；从下一次调用累计 CycleMs。等待、完成和故障没有工序超时。内部变量名称、计时和边沿存储方式不属于公开接口。

## R04 新周期启动

只在等待阶段（StateCode 0）接受新的 StartCmd 上升沿，同时要求 AutoMode、WorkpiecePresent、ClampOpen、MasterValid、GaugeHome、GaugeStopped、GaugeReady 成立，GaugeBusy、GaugeDone、SelectorBusy、SelectorDone 均不成立，且 SelectorLocked 成立。全局故障仍优先。未满足条件的启动不排队，持续按住不重复触发；在故障或恢复中按住的启动也必须释放后再按才能开始。

接受启动时，内部记录“通规合格”、“止规合格”、“不合格锁存”三个标志均初始化为不成立。

## R05 夹紧与通规选择

接受周期后进入夹紧阶段（10），发出 ClampCloseCmd。收到 ClampClosed 确认后进入选择通规阶段（20）。

在阶段 20，发出 SelectExecute 请求选择通规（SelectRequest=1）。收到 SelectorBusy 确认后进入阶段 21。在阶段 21，等待 SelectorDone 且 SelectorBusy 为假、SelectorLocked 为真、SelectedGauge 等于 1。满足后进入阶段 22。在阶段 22，发出 SelectAck 应答选择结果，等待 SelectorDone 清除（即 SelectorDone 为假）且 SelectorLocked 保持、SelectedGauge 仍为 1。满足后进入请求通规旋入阶段（30）。

## R06 通规旋入与结果判定

在阶段 30，发出 GaugeExecute 请求通规旋入（GaugeRequest=1）。收到 GaugeBusy 确认后进入阶段 31。

在阶段 31，等待 GaugeDone 且 GaugeBusy 为假。此时读取 PenetrationMm、PeakTorqueNm 和 FullDepth。
- 若 FullDepth 为真，且 PenetrationMm 在 7.9 至 8.1 mm 之间（含边界），且 PeakTorqueNm 在 0.05 至 0.8 N·m 之间（含边界），则判定通规合格，内部标志“通规合格”置为成立，进入阶段 32。
- 若上述合格条件不满足，但 GaugeDone 为真且 GaugeBusy 为假，则判定通规不合格，内部标志“不合格锁存”置为成立，进入阶段 32。

在阶段 32，等待 GaugeHome 且 GaugeStopped 成立，确认量规完全旋出且驱动停止，进入阶段 33。

在阶段 33，发出 GaugeAck 应答通规结果，等待 GaugeReady 且 GaugeBusy、GaugeDone 均清除，进入阶段 34。

在阶段 34，根据内部标志分流：若“不合格锁存”成立，直接进入松夹阶段（80）；若“通规合格”成立，进入选择止规阶段（40）。

## R07 止规选择与旋入

在阶段 40，发出 SelectExecute 请求选择止规（SelectRequest=2）。收到 SelectorBusy 确认后进入阶段 41。在阶段 41，等待 SelectorDone 且 SelectorBusy 为假、SelectorLocked 为真、SelectedGauge 等于 2。满足后进入阶段 42。在阶段 42，发出 SelectAck 应答选择结果，等待 SelectorDone 清除且 SelectorLocked 保持、SelectedGauge 仍为 2。满足后进入请求止规旋入阶段（50）。

在阶段 50，发出 GaugeExecute 请求止规旋入（GaugeRequest=2）。收到 GaugeBusy 确认后进入阶段 51。

在阶段 51，等待 GaugeDone 且 GaugeBusy 为假。此时读取 EngagementTurns、PeakTorqueNm 和 TorqueLimitReached。
- 若 TorqueLimitReached 为真，且 EngagementTurns 小于等于 2.0 圈，且 PeakTorqueNm 在 0.15 至 0.8 N·m 之间（含边界），则判定止规合格，内部标志“止规合格”置为成立，进入阶段 52。
- 若上述合格条件不满足，但 GaugeDone 为真且 GaugeBusy 为假，则判定止规不合格，内部标志“不合格锁存”置为成立，进入阶段 52。

在阶段 52，等待 GaugeHome 且 GaugeStopped 成立，进入阶段 53。在阶段 53，发出 GaugeAck 应答止规结果，等待 GaugeReady 且 GaugeBusy、GaugeDone 均清除，进入阶段 54。

在阶段 54，根据内部标志分流：若“不合格锁存”成立，或（“通规合格”与“止规合格”均成立），则进入松夹阶段（80）。

## R08 松夹与完成交接

在阶段 80，发出 ClampOpenCmd 请求松夹。松夹请求仅在阶段 80 且量规处于安全状态（GaugeHome、GaugeStopped、GaugeReady、非 GaugeBusy、非 GaugeDone）且选择机构锁定（SelectorLocked、非 SelectorBusy、非 SelectorDone）时发出。

收到 ClampOpen 确认后，根据内部标志进入完成阶段：
- 若“不合格锁存”成立，进入不合格隔离阶段（91），RejectCount 增加一次。
- 若“通规合格”与“止规合格”均成立且“不合格锁存”不成立，进入合格完成阶段（90），GoodCount 增加一次。

完成阶段需 CycleAck 且 WorkpiecePresent 为假才回等待阶段（0）。确认调用不同时接受新周期。计数不因确认或故障复位清零。

## R09 工艺指令与输出

ClampCloseCmd 在阶段 10 至 54 期间为真，其他阶段为假。
ClampOpenCmd 仅在阶段 80 且满足 R08 所述安全条件时为真，其他情况为假。
SelectExecute 在阶段 20 和 40 期间，且量规安全、夹具夹紧、工件在位时为真，其他情况为假。
SelectAck 在阶段 22 和 42 期间为真，其他情况为假。
SelectAbort 仅在锁存故障（999）时为真。
GaugeExecute 在阶段 30 和 50 期间，且量规就绪、选择机构锁定、夹具夹紧、工件在位时为真，其他情况为假。
GaugeAck 在阶段 33 和 53 期间，且量规回位且停止时为真，其他情况为假。
GaugeAbort 仅在锁存故障（999）时为真。
SelectRequest 在阶段 20-22 期间为 1，阶段 40-42 期间为 2，其他阶段为 0。
GaugeRequest 在阶段 30-33 期间为 1，阶段 50-53 期间为 2，其他阶段为 0。
QualityOK 仅在阶段 90 为真。
QualityNOK 仅在阶段 91 为真。
未要求的 BOOL 动作每次都写 FALSE，不能保留旧命令。

## R10 工序时限

夹紧（10）、选择通规等待接收（20）、确认通规选位（21）、应答通规选择（22）、请求通规旋入（30）、等待通规完成（31）、确认通规退出（32）、应答通规结果（33）、通规结果分流（34）、选择止规等待接收（40）、确认止规选位（41）、应答止规选择（42）、请求止规旋入（50）、等待止规完成（51）、确认止规退出（52）、应答止规结果（53）、止规结果分流（54）、松夹（80）各允许等待 3000 ms。超时代码依次为 110、120、121、122、130、131、132、133、134、140、141、142、150、151、152、153、154、180。累计到达或超过时限且没有该阶段正常完成反馈时锁存超时；正常反馈恰在时限调用到达时先接受反馈。不同工序不串算时间，全局故障先于正常反馈和超时。

## R11 全局诊断顺序

若调用开始时还未处于锁存故障，按调用开始时的阶段和当前采样输入依次检查，第一项成立即锁存，当前扫描不再正常推进：

1. SafetyOK 为假：1。
2. 周期工序执行中（阶段不属于 0、90、91）StopCmd 为真：2。
3. 周期工序执行中 AutoMode 为假：3。
4. CycleMs 小于等于 0 或大于 100 ms：4。
5. PenetrationMm 为 NaN 或正负无穷：900。
6. EngagementTurns 为 NaN 或正负无穷：901。
7. PeakTorqueNm 为 NaN 或正负无穷：902。
8. AirOK 为假：5。
9. ClampClosed 与 ClampOpen 同时为真：6。
10. GaugeEnabled 为假、GaugeAlarm 为真、SelectorEnabled 为假或 SelectorAlarm 为真：7。
11. 周期工序执行中（阶段属于 10-54）WorkpiecePresent 为假：8。
12. 周期工序执行中（阶段属于 20-54）ClampClosed 为假：9。
13. 周期工序执行中（阶段属于 10-54）MasterValid 为假：10。
14. GaugeBusy 与 GaugeDone 同时为真，或 SelectorBusy 与 SelectorDone 同时为真：11。
15. GaugeBusy 为真且阶段不属于 30、31、33、50、51、53：12。
16. GaugeDone 为真且阶段不属于 31、32、33、51、52、53：13。
17. 阶段属于 31、51 且 GaugeBusy、GaugeDone 均为假：14。
18. SelectorBusy 为真且阶段不属于 20、21、22、40、41、42：15。
19. SelectorDone 为真且阶段不属于 21、22、41、42：16。
20. 阶段属于 21、41 且 SelectorBusy、SelectorDone 均为假：17。
21. 阶段属于 10、20、21、22、34、40、41、42、54、80 且量规未处于安全状态（非 GaugeHome 或非 GaugeStopped 或非 GaugeReady 或 GaugeBusy 或 GaugeDone）：18。
22. 阶段属于 10、30-34、50-54、80 且选择机构未锁定（非 SelectorLocked 或 SelectorBusy 或 SelectorDone）：19。
23. 阶段属于 30-34 且 SelectedGauge 不等于 1：20。
24. 阶段属于 50-54 且 SelectedGauge 不等于 2：21。
25. 阶段属于 30-33 且（GaugeBusy 或 GaugeDone）且 ActiveGauge 不等于 1：22。
26. 阶段属于 50-53 且（GaugeBusy 或 GaugeDone）且 ActiveGauge 不等于 2：23。
27. 阶段 21 且 SelectorDone 为真且 SelectedGauge 不等于 1：24。
28. 阶段 41 且 SelectorDone 为真且 SelectedGauge 不等于 2：25。
29. 阶段属于 33、53 且（非 GaugeHome 或非 GaugeStopped）：26。
30. PenetrationMm、EngagementTurns 或 PeakTorqueNm 任一小于 0.0：27。

## R12 故障保持与外部恢复

只在调用开始已经处于锁存故障时接受人工复位。ResetCmd 必须成立，并且以下条件必须全部按所列逻辑满足：（（SafetyOK成立，并且AirOK成立，并且ClampOpen成立，并且ClampClosed不成立，并且GaugeEnabled成立，并且GaugeAlarm不成立，并且SelectorEnabled成立，并且SelectorAlarm不成立，并且MasterValid成立，并且GaugeHome成立，并且GaugeStopped成立，并且GaugeReady成立，并且GaugeBusy不成立，并且GaugeDone不成立，并且SelectorLocked成立，并且SelectorBusy不成立，并且SelectorDone不成立），并且PenetrationMm为有限 binary32 数，并且EngagementTurns为有限 binary32 数，并且PeakTorqueNm为有限 binary32 数）。满足时清除故障码，返回 装入已加工螺纹件，确认量规参考与机构净空（HMI 0）。不额外增加其他输入条件；条件不满足则保持原故障。

有效复位将本周期的事件历史恢复为尚未发生，本批计量值和进度记录恢复为零；累计 GoodCount、RejectCount 保留。本次恢复调用不再处理正常工序或新启动，启动沿仍被观察并消耗。后续非故障调用重新按全局诊断规则检查，非法周期或测量输入不因前次成功恢复而永久豁免。

## R13 状态、数值和互锁约定

Busy 只表示上述周期工序（阶段不属于 0、90、91、999）；CycleDone 只在完成（90、91）；Fault 只在锁存故障（999）；FaultCode 在无故障时为零。StateCode、计数及全部输出每次完整更新。

REAL 使用 IEEE 754 binary32，按最近值、偶数舍入；包含 NaN、正负无穷、正负零及次正规数，不用 LREAL 或快速浮点替代。DINT 按有符号 32 位模运算。夹紧与松夹不得同时请求；GaugeExecute 必须有夹紧和工件在位；松夹必须有量规安全且选择机构锁定。

## R98 扫描与边界的共同约定

新实例从等待阶段开始，故障码、累计计数和本批数值记录为零，本周期事件历史均为尚未发生。每个调用只使用一次采样输入。开始时已故障则只处理所列恢复条件；否则先按故障列表的先后顺序锁存第一个全局诊断，命中时不再正常推进。未发生全局故障才处理正常工艺，正常完成反馈或已规定的质量判定优先于同阶段等待超时；一调用最多接受一个工艺阶段规则。

各项时限在累计等待达到或超过门槛时成立，恰好相等也属于到期；不能把“超过”理解为必须再多等一个扫描。进入阶段的扫描不计入新阶段等待，从下一调用开始累加 CycleMs；没有阶段变化的事件确认不清等待时间。各阶段不得串用计时。所有输出在调用末尾按已接受事件和同一采样输入完整更新。

每个扫描都观察启动沿，包括故障和恢复扫描。未被接受的启动不排队，保持按下不能在恢复后自行开始。新故障不能在同一扫描被复位；完成交接和新启动也不能合并为同一调用。累计合格/拒收计数仅在相应完成阶段被新进入时加一，交接及人工复位不清零。REAL 阈值按 binary32 最近偶数舍入解释，DINT 运算遵循有符号32位模语义。
