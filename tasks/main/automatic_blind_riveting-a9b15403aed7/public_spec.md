# 薄板总成自动抽芯铆接与逐枚废芯回收：公开工艺需求

## R01 交付与接口

编写 IEC 61131-3 ST 功能块 DUT。仅提交完整 ST，注释使用 (* ... *)，不包含 PROGRAM、CONFIGURATION、内联 C 或厂商专有语法。内部变量、辅助块、阶段表示和存储布局自由，不要求任何参考实现的内部命名。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、AirOK、ClampClosed、ClampOpen、HoleAligned、ToolHome、ToolAtWork、NoseClosed、RivetPresent、FeedReady、FeedBusy、FeedDone、FeedAlarm、RivetStock、SetReady、SetBusy、SetDone、SetAlarm、PullHome、MandrelBroken、CurveOK、VacuumReady、VacuumFlow、TubeClear、BinFull、SpentSeen。

DINT 输入：CycleMs、ActiveProfile。

REAL 输入：ContactForceN、PeakForceN、SetStrokeMm。

BOOL 输出：Busy、CycleDone、Fault、ClampCloseCmd、ClampOpenCmd、ToolAdvanceCmd、ToolRetractCmd、FeedCmd、FeedAck、SetExecute、SetAbort、SetAck、VacuumCmd、QualityOK、QualityNOK。

DINT 输出：StateCode、FaultCode、GoodCount、RejectCount、ProfileRequest。

SafetyOK 是外部独立保护系统许可；监督动作请求不等于执行器真实动作反馈。机械保持、独立联锁、驱动内部闭环及化学/热力过程的实体安全由外部系统承担。本任务只评价规定的接口轨迹，不表示现场安全认证。

## R02 设备分工与工艺概览

设备执行薄板总成的自动抽芯铆接与废芯回收。工艺顺序为：板件夹紧 → 净空位单钉送料 → 插入并压靠 → 抽芯铆接监控及断芯 → 拉杆回位和本次废芯回收 → 退枪松夹 → 总成分流。

专用运动控制器负责铆枪进给、抽芯动作、拉杆运动及内部保护，PLC 负责夹具监督、送料/铆接/回收的请求/应答握手及质量判定。SetExecute 是等待接收期间保持的请求电平，SetBusy 表示控制器接收并执行，SetDone 表示加工完成，PullHome 表示拉杆回到安全位置。SpentSeen 表示废芯传感器检测到废芯，MandrelBroken 表示拉杆断裂确认。真空系统负责废芯收集，VacuumReady 表示真空系统就绪，VacuumFlow 表示抽吸流动正常，TubeClear 表示管道畅通，BinFull 表示收集箱已满。

## R03 初值与扫描语义

新实例从等待阶段开始，故障码和计数为零。公开 HMI 码固定为：等待 0、夹紧 10、请求送料 20、确认供钉 25、清送料结果 26、枪头推进 30、确认压靠 40、请求铆接 45、等待铆接完成 50、拉杆回位 55、废芯回收确认 60、枪头退回 65、松夹分流 70、合格完成 90、拒收完成 91、锁存故障 999。91 为拒收码，本任务可主动进入，RejectCount 在拒收完成时增加。

每次调用最多推进一个正常工序，所有动作和状态输出反映本次调用结束时的阶段。新进入工序的调用不计入该工序后续等待时间；从下一次调用累计 CycleMs。等待、完成和故障没有工序超时。内部变量名称、计时和边沿存储方式不属于公开接口。

本周期内需要记录四个工艺事件标志，新实例或故障恢复后均初始化为不成立：
1. 供钉确认标志：在确认供钉阶段成功进入下一阶段时置为成立，表示本周期已确认铆钉在位且枪嘴闭合。
2. 质量合格标志：在等待铆接完成阶段，若铆接结果满足合格条件（CurveOK 且 PeakForceN 在 3000.0 至 5000.0 N 之间且 SetStrokeMm 在 3.0 至 5.0 mm 之间）时置为成立。
3. 质量拒收标志：在等待铆接完成阶段，若铆接结果不满足合格条件（即 SetDone、非 SetBusy、MandrelBroken 成立，但未满足合格条件）时置为成立。
4. 废芯回收标志：在等待铆接完成、拉杆回位或废芯回收确认阶段，若 SpentSeen、MandrelBroken 均成立且该标志尚未置位，则置为成立，表示本周期已确认废芯回收。

## R04 新周期启动

只在等待阶段接受新的 StartCmd 上升沿，同时要求 AutoMode、WorkpiecePresent、ClampOpen、ToolHome、HoleAligned、FeedReady、RivetStock、VacuumReady、TubeClear、SetReady、PullHome 成立，FeedBusy、FeedDone、RivetPresent、SetBusy、SetDone、BinFull、MandrelBroken、SpentSeen 均不成立。接受启动时，将 R03 中定义的四个工艺事件标志全部重置为不成立。全局故障仍优先。未满足条件的启动不排队，持续按住不重复触发；在故障或恢复中按住的启动也必须释放后再按才能开始。

## R05 夹紧与送料握手

接受周期后夹紧，收到 ClampClosed 才进入请求送料阶段。请求送料阶段发出 FeedCmd，收到 FeedBusy 确认进入确认供钉阶段。确认供钉阶段必须同时满足 FeedDone、非 FeedBusy、RivetPresent、NoseClosed 才进入清送料结果阶段，此时将供钉确认标志置为成立。清送料结果阶段必须同时满足 FeedReady、非 FeedBusy、非 FeedDone 才进入枪头推进阶段。不能在一次调用中跨过这些阶段。

## R06 枪头推进与压靠确认

枪头推进阶段发出 ToolAdvanceCmd，收到 ToolAtWork 确认进入压靠确认阶段。压靠确认阶段必须同时满足 ContactForceN 在 80.0 至 120.0 N 之间（含边界）、SetReady、非 SetBusy、非 SetDone、PullHome、非 MandrelBroken、非 SpentSeen 才进入请求铆接阶段。

## R07 铆接执行与质量判定

请求铆接阶段发出 SetExecute，收到 SetBusy 确认进入等待铆接完成阶段。等待铆接完成阶段首先检查废芯回收：若 SpentSeen、MandrelBroken 均成立且废芯回收标志尚未置位，则置废芯回收标志为成立。随后判定铆接结果：必须同时满足 SetDone、非 SetBusy、MandrelBroken。若 CurveOK 且 PeakForceN 在 3000.0 至 5000.0 N 之间（含边界）且 SetStrokeMm 在 3.0 至 5.0 mm 之间（含边界），则置质量合格标志为成立；否则置质量拒收标志为成立。无论合格或拒收，均进入拉杆回位阶段。

## R08 拉杆回位与废芯回收

拉杆回位阶段若 SpentSeen、MandrelBroken 均成立且废芯回收标志尚未置位，则置废芯回收标志为成立。必须同时满足 PullHome、非 SetBusy 才进入废芯回收确认阶段。废芯回收确认阶段若 SpentSeen、MandrelBroken 均成立且废芯回收标志尚未置位，则置废芯回收标志为成立。必须同时满足废芯回收标志已成立、PullHome、非 SetBusy 才进入枪头退回阶段。若未收到本次废芯回收确认，不得退出枪头。

## R09 枪头退回与松夹分流

枪头退回阶段发出 ToolRetractCmd，收到 ToolHome 确认进入松夹分流阶段。松夹分流阶段发出 ClampOpenCmd，收到 ClampOpen 确认后，若供钉确认标志、质量合格标志、废芯回收标志均成立且质量拒收标志不成立，则进入合格完成阶段，GoodCount 增加一次；若质量拒收标志成立，则进入拒收完成阶段，RejectCount 增加一次。持续完成不得重复增加计数。完成需 CycleAck 且 WorkpiecePresent 为假才回等待；确认调用不同时接受新周期。计数不因确认或故障复位清零。

## R10 工艺指令与输出

ClampCloseCmd 在夹紧、请求送料、确认供钉、清送料结果、枪头推进、压靠确认、请求铆接、等待铆接完成、拉杆回位、废芯回收确认、枪头退回阶段为真；其他阶段为假。

ClampOpenCmd 仅在松夹分流阶段且 ToolHome、PullHome、非 SetBusy、废芯回收标志已成立时发出。

ToolAdvanceCmd 仅在枪头推进阶段为真。

ToolRetractCmd 仅在枪头退回阶段且 PullHome、非 SetBusy、废芯回收标志已成立时发出。

FeedCmd 仅在请求送料阶段且 ToolHome、PullHome 时发出。

FeedAck 在清送料结果阶段为真，或在等待/完成阶段且 CycleAck 为真时发出。

SetExecute 仅在请求铆接阶段为真。

SetAbort 仅在锁存故障时为真。

SetAck 在等待/完成阶段且 CycleAck、PullHome、非 SetBusy 时发出。

VacuumCmd 在请求铆接、等待铆接完成、拉杆回位、废芯回收确认、锁存故障阶段为真。

QualityOK 仅在合格完成阶段为真。

QualityNOK 仅在拒收完成阶段为真。

ProfileRequest 在请求铆接、等待铆接完成、拉杆回位、废芯回收确认阶段为 1，其他阶段为 0。

未要求的 BOOL 动作每次都写 FALSE，不能保留旧命令。

## R11 工序时限

夹紧、请求送料、确认供钉、清送料结果、枪头推进、压靠确认、请求铆接、等待铆接完成、拉杆回位、废芯回收确认、枪头退回、松夹分流各允许等待 3000 ms，超时代码依次为 110、120、125、126、130、140、145、150、155、160、165、170。累计到达或超过时限且没有该阶段正常完成反馈时锁存超时；正常反馈恰在时限调用到达时先接受反馈。不同工序不串算时间，全局故障先于正常反馈和超时。

## R12 全局诊断顺序

若调用开始时还未处于锁存故障，按调用开始时的阶段和当前采样输入依次检查，第一项成立即锁存，当前扫描不再正常推进：

1. SafetyOK 为假：1。
2. 周期工序执行中 StopCmd 为真：2；等待或完成不触发此项。
3. 周期工序执行中 AutoMode 为假：3；等待或完成不触发此项。
4. CycleMs 不在 1–100 ms（含边界）：4。
5. ContactForceN 为 NaN 或正负无穷：900。
6. PeakForceN 为 NaN 或正负无穷：901。
7. SetStrokeMm 为 NaN 或正负无穷：902。
8. AirOK 为假：5。
9. ClampClosed 与 ClampOpen 同时为真：6。
10. ToolHome 与 ToolAtWork 同时为真：7。
11. FeedAlarm 或 SetAlarm 为真：8。
12. 请求送料至枪头退回阶段 ClampClosed 为假：9。
13. 夹紧至枪头退回阶段 WorkpiecePresent 为假：10。
14. 夹紧至请求铆接阶段 HoleAligned 为假：11。
15. 清送料结果至请求铆接阶段 RivetPresent 或 NoseClosed 为假：12。
16. 请求送料至清送料结果阶段 ToolHome 为假：13。
17. 压靠确认至废芯回收确认阶段 ToolAtWork 为假：14。
18. 请求铆接或等待铆接完成阶段 ContactForceN 不在 80.0 至 120.0 N 之间：15。
19. 夹紧至枪头退回阶段 VacuumReady 为假、BinFull 为真或 TubeClear 为假：16。
20. 等待铆接完成至废芯回收确认阶段 VacuumFlow 为假：17。
21. 夹紧至请求铆接阶段 SpentSeen 为真：18。
22. 请求送料阶段 FeedDone 为真：19。
23. 确认供钉阶段 FeedBusy 和 FeedDone 均为假：20。
24. 请求铆接阶段 SetDone 或 MandrelBroken 为真：21。
25. 等待铆接完成阶段 SetBusy 和 SetDone 均为假：22。
26. 请求铆接或等待铆接完成阶段 SetBusy 或 SetDone 为真且 ActiveProfile 不等于 1：23。
27. 等待铆接完成至废芯回收确认阶段 SpentSeen 为真但 MandrelBroken 为假：24。
28. ContactForceN、PeakForceN 或 SetStrokeMm 小于 0.0：25。
29. PeakForceN 大于 6000.0 或 SetStrokeMm 大于 8.0：26。
30. 等待铆接完成阶段 SetDone、非 SetBusy、非 MandrelBroken：27。

## R13 故障保持

保持首个 FaultCode，后续诊断不覆盖。故障中 SetAbort 为真，夹紧、松夹和加工请求输出为假，速度及进给指令为零；不由 PLC 发起自动退丝、松夹或重新加工。发生新故障的同一次调用，即使 ResetCmd 同时为真也不能立刻清除该故障。

## R14 外部恢复

只在调用开始已经处于锁存故障时接受人工复位。ResetCmd 必须成立，并且以下条件必须全部按所列逻辑满足：（（SafetyOK成立，并且AirOK成立，并且ToolHome成立，并且ToolAtWork不成立，并且ClampOpen成立，并且ClampClosed不成立，并且PullHome成立，并且SetBusy不成立，并且SetAlarm不成立，并且FeedBusy不成立，并且FeedAlarm不成立，并且TubeClear成立，并且BinFull不成立，并且VacuumReady成立），并且ContactForceN为有限 binary32 数，并且PeakForceN为有限 binary32 数，并且SetStrokeMm为有限 binary32 数）。满足时清除故障码，返回 装件与铆枪、送料及废芯路径就绪（HMI 0）。不额外增加其他输入条件；条件不满足则保持原故障。

有效复位将本周期的事件历史恢复为尚未发生，本批计量值和进度记录恢复为零；累计 GoodCount、RejectCount 保留。本次恢复调用不再处理正常工序或新启动，启动沿仍被观察并消耗。后续非故障调用重新按全局诊断规则检查，非法周期或测量输入不因前次成功恢复而永久豁免。

## R15 状态、数值和互锁约定

Busy 只表示上述周期工序；CycleDone 只在完成；Fault 只在锁存故障；FaultCode 在无故障时为零。StateCode、计数及全部输出每次完整更新。

REAL 使用 IEEE 754 binary32，按最近值、偶数舍入；包含 NaN、正负无穷、正负零及次正规数，不用 LREAL 或快速浮点替代。DINT 按有符号 32 位模运算。夹紧与松夹不得同时请求；SetExecute 必须有夹紧和工件在位；松夹必须有刀具回位且加工非 Busy。

## R98 扫描与边界的共同约定

新实例从等待阶段开始，故障码、累计计数和本批数值记录为零，本周期事件历史均为尚未发生。每个调用只使用一次采样输入。开始时已故障则只处理所列恢复条件；否则先按故障列表的先后顺序锁存第一个全局诊断，命中时不再正常推进。未发生全局故障才处理正常工艺，正常完成反馈或已规定的质量判定优先于同阶段等待超时；一调用最多接受一个工艺阶段规则。

各项时限在累计等待达到或超过门槛时成立，恰好相等也属于到期；不能把“超过”理解为必须再多等一个扫描。进入阶段的扫描不计入新阶段等待，从下一调用开始累加 CycleMs；没有阶段变化的事件确认不清等待时间。各阶段不得串用计时。所有输出在调用末尾按已接受事件和同一采样输入完整更新。

每个扫描都观察启动沿，包括故障和恢复扫描。未被接受的启动不排队，保持按下不能在恢复后自行开始。新故障不能在同一扫描被复位；完成交接和新启动也不能合并为同一调用。累计合格/拒收计数仅在相应完成阶段被新进入时加一，交接及人工复位不清零。REAL 阈值按 binary32 最近偶数舍入解释，DINT 运算遵循有符号32位模语义。
