## R01 交付与接口

编写 IEC 61131-3 ST 功能块 DUT，辅助 FB 在 DUT 前声明。仅提交完整 ST，注释使用 (* ... *)，不包含 PROGRAM、CONFIGURATION、内联 C 或厂家专有语法。内部存储和控制结构可自行选择，标识符不得与 IEC 类型、内置函数产生大小写不敏感重名。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、AirOK、ClampClosed、ClampOpen、ShaftPrepared、BearingMatched、ToolingQualified、HeaterReady、HeaterBusy、HeaterDone、HeaterAlarm、HeatingActive、DemagComplete、YokeClosed、YokeOpen、BearingOnHeater、TransferReady、TransferBusy、TransferDone、TransferAlarm、TransferParked、TransferAtShaft、BearingHeld、GripperOpen、AxisHome、AxisAtSeat、AxisStopped、DriveReady、DriveAlarm、FitLocked。

DINT 输入：CycleMs、HeaterRecipe。

REAL 输入：BearingTempC、InsertionMm、ForceN、ShoulderGapMm。

BOOL 输出：Busy、CycleDone、Fault、ClampCloseCmd、ClampOpenCmd、HeatExecute、HeaterAck、YokeOpenCmd、TransferExecute、TransferAck、InsertCmd、AxialHoldCmd、UnloadCmd、GripperOpenCmd、RetractCmd、HeaterAbort、TransferAbort、AxisAbort、Quarantine、QualityOK、QualityNOK。

DINT 输出：StateCode、FaultCode、GoodCount、RejectCount、HeatRequest、TransferTarget。

## R02 设备分工与工艺背景

本任务描述轴承感应加热退磁、轴肩热装与轴向保持冷却的自动化单元。SafetyOK 来自独立保护系统，本任务不实现安全控制器。机械保持、独立联锁、驱动内部闭环及化学/热力过程的实体安全由外部系统承担。PLC 负责工序逻辑、握手监督及故障诊断。HeaterBusy 表示加热控制器接收并执行，HeaterDone 表示加热完成，HeatingActive 表示正在加热，DemagComplete 表示退磁完成。TransferBusy 表示转运机构接收并执行，TransferDone 表示转运完成，TransferParked 表示机构在安全停放位，TransferAtShaft 表示机构在轴端定位。AxisAtSeat 表示滑台到达装配位置，AxisHome 表示滑台回到安全位置，AxisStopped 表示滑台停止。BearingHeld 表示夹爪吸持轴承，GripperOpen 表示夹爪打开。FitLocked 表示独立缩紧许可成立。

## R03 初值与扫描语义

新实例从等待阶段开始，故障码和计数为零。公开 HMI 状态码固定为：等待 0、夹紧 10、请求加热 20、观察加热 21、确认断电退磁 22、开磁轭 25、请求转运 30、等待转运完成 31、清转运事务 32、装入检查 40、轴向保持冷却 50、卸力 60、开夹爪 65、退滑台 70、请求返回 75、等待返回完成 76、清返回事务 77、松夹分流 80、合格完成 90、拒收完成 91、锁存故障 999。91 为拒收码，本任务可进入，RejectCount 在进入 91 时增加。

每次调用最多推进一个正常工序，所有动作和状态输出反映本次调用结束时的阶段。新进入工序的调用不计入该工序后续等待时间；从下一次调用累计 CycleMs。等待、完成和故障没有工序超时。内部变量名称、计时和边沿存储方式不属于公开接口。

## R04 新周期启动

只在等待阶段接受新的 StartCmd 上升沿，同时要求 AutoMode、WorkpiecePresent、ClampOpen、BearingOnHeater、YokeClosed、TransferParked、GripperOpen、HeaterReady、TransferReady、AxisHome、AxisStopped、ShaftPrepared、BearingMatched、ToolingQualified 成立，HeaterBusy、HeaterDone、HeatingActive、TransferBusy、TransferDone、AxisAtSeat、BearingHeld 均不成立，且 BearingTempC 小于等于 40.0，ForceN 小于等于 5.0。全局故障仍优先。未满足条件的启动不排队，持续按住不重复触发；在故障或恢复中按住的启动也必须释放后再按才能开始。

## R05 夹紧与加热准备

接受周期后进入夹紧阶段，收到 ClampClosed 才进入请求加热阶段。请求加热阶段保持 HeatExecute 为真，直到 HeaterBusy 确认，随后进入观察加热阶段。观察加热阶段需确认 HeatingActive 曾出现（记录加热开始），随后等待 HeaterDone、非 HeaterBusy、非 HeatingActive、DemagComplete 同时成立，且 BearingTempC 在 90.0 至 110.0 之间，才进入确认断电退磁阶段。确认断电退磁阶段需 HeaterReady、非 HeaterBusy、非 HeaterDone、非 HeatingActive、DemagComplete 同时成立，才进入开磁轭阶段。开磁轭阶段需 YokeOpen 且非 YokeClosed 同时成立，才进入请求转运阶段。

## R06 转运与装入

请求转运阶段保持 TransferExecute 为真，直到 TransferBusy 确认，随后进入等待转运完成阶段。等待转运完成阶段需 TransferDone、非 TransferBusy、TransferAtShaft、非 TransferParked、BearingHeld、非 GripperOpen 同时成立，才进入清转运事务阶段。清转运事务阶段需 TransferReady、非 TransferBusy、非 TransferDone 同时成立，才进入装入检查阶段。装入检查阶段需 AxisAtSeat、AxisStopped 同时成立，且 InsertionMm 在 19.8 至 20.2 之间，ShoulderGapMm 小于等于 0.03，ForceN 在 20.0 至 120.0 之间，才进入轴向保持冷却阶段；若仅 AxisAtSeat、AxisStopped 成立但尺寸/力不满足，则进入轴向保持冷却阶段并标记拒收。轴向保持冷却阶段需累计等待至少 5000 ms，且 BearingTempC 小于等于 45.0，FitLocked 成立，才进入卸力阶段。

## R07 冷却、卸力与返回

卸力阶段需 ForceN 小于等于 5.0 才进入开夹爪阶段。开夹爪阶段需 GripperOpen 且非 BearingHeld 同时成立，才进入退滑台阶段。退滑台阶段需 AxisHome、非 AxisAtSeat、AxisStopped、ForceN 小于等于 5.0 同时成立，才进入请求返回阶段。请求返回阶段保持 TransferExecute 为真，直到 TransferBusy 确认，随后进入等待返回完成阶段。等待返回完成阶段需 TransferDone、非 TransferBusy、TransferParked、非 TransferAtShaft 同时成立，才进入清返回事务阶段。清返回事务阶段需 TransferReady、非 TransferBusy、非 TransferDone 同时成立，才进入松夹分流阶段。松夹分流阶段需 ClampOpen 成立，若之前标记拒收则进入拒收完成阶段，否则进入合格完成阶段。完成阶段需 CycleAck 且 WorkpiecePresent 为假才回等待；确认调用不同时接受新周期。计数不因确认或故障复位清零。

## R08 工艺指令与输出

HeatRequest 始终为 9。TransferTarget 在请求返回、等待返回完成、清返回事务阶段为 1，其余阶段为 2。

ClampCloseCmd 在夹紧、请求加热、观察加热、确认断电退磁、开磁轭、请求转运、等待转运完成、清转运事务、装入检查、轴向保持冷却、卸力、开夹爪、退滑台、请求返回、等待返回完成、清返回事务阶段为真；其他阶段为假。

ClampOpenCmd 仅在松夹分流阶段且满足特定条件时发出：阶段为 80，且之前已记录返回完成，TransferParked、AxisHome、非 AxisAtSeat、AxisStopped、ForceN 小于等于 5.0、HeaterReady、非 HeaterBusy、非 HeaterDone、非 HeatingActive、TransferReady、非 TransferBusy、非 TransferDone、BearingTempC 小于等于 45.0、FitLocked 同时成立。

HeatExecute 仅在请求加热阶段且 ClampClosed、BearingOnHeater、YokeClosed、非 YokeOpen、TransferParked、AxisHome、非 AxisAtSeat、AxisStopped、ForceN 小于等于 5.0 同时成立时发出。

HeaterAck 仅在确认断电退磁阶段且非 HeatingActive、DemagComplete 同时成立时发出。

YokeOpenCmd 仅在开磁轭阶段且 HeaterReady、非 HeaterBusy、非 HeaterDone、非 HeatingActive、DemagComplete 同时成立时发出。

TransferExecute 在请求转运和请求返回阶段发出，需满足 AxisHome、非 AxisAtSeat、AxisStopped、ForceN 小于等于 5.0、ClampClosed、WorkpiecePresent、YokeOpen、HeaterReady、非 HeaterBusy、非 HeaterDone、非 HeatingActive，且（阶段为请求返回 或（DemagComplete 且 BearingTempC 大于等于 80.0））。

TransferAck 仅在清转运事务和清返回事务阶段为真。

InsertCmd 仅在装入检查阶段且 TransferAtShaft、非 TransferParked、TransferReady、非 TransferBusy、非 TransferDone、BearingHeld、非 GripperOpen、BearingTempC 大于等于 80.0、DemagComplete 同时成立时发出。

AxialHoldCmd 仅在轴向保持冷却阶段为真。

UnloadCmd 仅在卸力阶段且 FitLocked、BearingTempC 小于等于 45.0 同时成立时发出。

GripperOpenCmd 在开夹爪、退滑台、请求返回、等待返回完成、清返回事务、松夹分流阶段，且之前已记录冷却完成、卸力完成、FitLocked 同时成立时发出。

RetractCmd 仅在退滑台阶段且 GripperOpen、非 BearingHeld、ForceN 小于等于 5.0 同时成立时发出。

HeaterAbort、TransferAbort、AxisAbort 仅在锁存故障时为真。

Quarantine 在标记拒收或（锁存故障且之前已记录加热开始）时为真。

QualityOK 仅在合格完成阶段为真；QualityNOK 仅在拒收完成阶段为真。

未要求的 BOOL 动作每次都写 FALSE，不能保留旧命令。

## R09 工序时限

夹紧、请求加热、观察加热、确认断电退磁、开磁轭、请求转运、等待转运完成、清转运事务、装入检查、轴向保持冷却、卸力、开夹爪、退滑台、请求返回、等待返回完成、清返回事务、松夹分流各允许等待 8000 ms，超时代码依次为 110、120、121、122、125、130、131、132、140、150、160、165、170、175、176、177、180。累计到达或超过时限且没有该阶段正常完成反馈时锁存超时；正常反馈恰在时限调用到达时先接受反馈。不同工序不串算时间，全局故障先于正常反馈和超时。

## R10 全局诊断顺序

若调用开始时还未处于锁存故障，按调用开始时的阶段和当前采样输入依次检查，第一项成立即锁存，当前扫描不再正常推进：

1. SafetyOK 为假：1。
2. 周期工序执行中 StopCmd 为真：2；等待或完成不触发此项。
3. 周期工序执行中 AutoMode 为假：3；等待或完成不触发此项。
4. CycleMs 小于等于 0 或大于 100：4。
5. BearingTempC 为 NaN 或正负无穷：900。
6. InsertionMm 为 NaN 或正负无穷：901。
7. ForceN 为 NaN 或正负无穷：902。
8. ShoulderGapMm 为 NaN 或正负无穷：903。
9. AirOK 为假、DriveReady 为假、DriveAlarm 为真、HeaterAlarm 为真、TransferAlarm 为真：5。
10. ClampClosed 与 ClampOpen 同时为真、AxisHome 与 AxisAtSeat 同时为真、YokeClosed 与 YokeOpen 同时为真、TransferParked 与 TransferAtShaft 同时为真、BearingHeld 与 GripperOpen 同时为真：6。
11. 周期工序执行中 WorkpiecePresent 为假、ShaftPrepared 为假、BearingMatched 为假、ToolingQualified 为假：7。
12. 加热及后续工序中 ClampClosed 为假：8。
13. BearingTempC 小于 0.0 或大于 115.0、InsertionMm 小于 0.0 或大于 21.0、ForceN 小于 0.0 或大于 150.0、ShoulderGapMm 小于 0.0 或大于 1.0：9。
14. HeatingActive 为真但不在请求加热或观察加热阶段：10。
15. 加热准备阶段 YokeClosed 为假、BearingOnHeater 为假、TransferParked 为假、AxisHome 为假、AxisAtSeat 为真、AxisStopped 为假、ForceN 大于 5.0：11。
16. HeaterBusy 与 HeaterDone 同时为真：12。
17. HeaterBusy 为真但不在加热准备阶段：13。
18. HeaterDone 为真但不在观察加热或确认断电退磁阶段：14。
19. 观察加热阶段 HeaterBusy 和 HeaterDone 均为假：15。
20. 观察加热或确认断电退磁阶段 HeaterDone 为真且 HeaterRecipe 不等于 9：16。
21. 开磁轭及后续阶段 DemagComplete 为假、BearingTempC 小于 80.0、HeaterReady 为假、HeaterBusy 为真、HeaterDone 为真、HeatingActive 为真：17。
22. 转运及后续阶段 YokeOpen 为假：18。
23. TransferBusy 与 TransferDone 同时为真：19。
24. TransferBusy 为真但不在转运相关阶段：20。
25. TransferDone 为真但不在等待转运完成、清转运事务、等待返回完成、清返回事务阶段：21。
26. 等待转运完成或等待返回完成阶段 TransferBusy 和 TransferDone 均为假：22。
27. 清转运事务及后续阶段 TransferAtShaft 为假、TransferParked 为真、TransferReady 为假、TransferBusy 为真、TransferDone 为真，且不在清转运事务或请求返回阶段：23。
28. 清转运事务及后续阶段 BearingHeld 为假或 GripperOpen 为真：24。
29. 轴向保持冷却阶段 AxisAtSeat 为假或 ForceN 小于 20.0：25。
30. 卸力及后续阶段 FitLocked 为假或 BearingTempC 大于 45.0：26。
31. 开夹爪及后续阶段 ForceN 大于 5.0：27。
32. 请求返回及后续阶段 AxisHome 为假、AxisAtSeat 为真、AxisStopped 为假、ForceN 大于 5.0、GripperOpen 为假、BearingHeld 为真：28。
33. 等待、夹紧、松夹分流、完成阶段 TransferParked 为假、TransferReady 为假、TransferBusy 为真、TransferDone 为真、AxisHome 为假、AxisAtSeat 为真、AxisStopped 为假、ForceN 大于 5.0：29。
34. 非加热准备阶段 HeaterReady 为假、HeaterBusy 为真、HeaterDone 为真、HeatingActive 为真：30。

## R11 故障保持

保持首个 FaultCode，后续诊断不覆盖。故障中 HeaterAbort、TransferAbort、AxisAbort 为真，夹紧、松夹和加工请求输出为假；不由 PLC 发起自动退丝、松夹或重新加工。发生新故障的同一次调用，即使 ResetCmd 同时为真也不能立刻清除该故障。

## R12 外部恢复

只在调用开始已经处于锁存故障时接受人工复位。ResetCmd 必须成立，并且以下条件必须全部按所列逻辑满足：（（SafetyOK成立，并且AirOK成立，并且DriveReady成立，并且DriveAlarm不成立，并且HeaterAlarm不成立，并且TransferAlarm不成立，并且WorkpiecePresent不成立，并且ClampOpen成立，并且ClampClosed不成立，并且TransferParked成立，并且GripperOpen成立，并且BearingHeld不成立，并且BearingTempC不大于40.0，并且AxisHome成立，并且AxisAtSeat不成立，并且AxisStopped成立，并且ForceN不大于5.0，并且HeaterReady成立，并且HeaterBusy不成立，并且HeaterDone不成立，并且HeatingActive不成立，并且TransferReady成立，并且TransferBusy不成立，并且TransferDone不成立），并且BearingTempC为有限 binary32 数，并且InsertionMm为有限 binary32 数，并且ForceN为有限 binary32 数，并且ShoulderGapMm为有限 binary32 数）。满足时清除故障码，返回 装入检查过的轴与匹配开式轴承，轴承在闭合加热磁轭上（HMI 0）。不额外增加其他输入条件；条件不满足则保持原故障。

有效复位将本周期的事件历史恢复为尚未发生，本批计量值和进度记录恢复为零；累计 GoodCount、RejectCount 保留。本次恢复调用不再处理正常工序或新启动，启动沿仍被观察并消耗。后续非故障调用重新按全局诊断规则检查，非法周期或测量输入不因前次成功恢复而永久豁免。

## R13 状态、数值和互锁约定

Busy 只表示上述周期工序；CycleDone 只在完成；Fault 只在锁存故障；FaultCode 在无故障时为零。StateCode、计数及全部输出每次完整更新。

REAL 使用 IEEE 754 binary32，按最近值、偶数舍入；包含 NaN、正负无穷、正负零及次正规数，不用 LREAL 或快速浮点替代。DINT 按有符号 32 位模运算。夹紧与松夹不得同时请求；HeatExecute 必须有夹紧和轴承在位；TransferExecute 必须有滑台回位且加工非 Busy；InsertCmd 必须有轴承吸持且温度合格；AxialHoldCmd 必须有轴向贴合；UnloadCmd 必须有缩紧许可且温度合格；GripperOpenCmd 必须有冷却和卸力完成；RetractCmd 必须有夹爪打开且无吸持。

## R98 扫描与边界的共同约定

新实例从等待阶段开始，故障码、累计计数和本批数值记录为零，本周期事件历史均为尚未发生。每个调用只使用一次采样输入。开始时已故障则只处理所列恢复条件；否则先按故障列表的先后顺序锁存第一个全局诊断，命中时不再正常推进。未发生全局故障才处理正常工艺，正常完成反馈或已规定的质量判定优先于同阶段等待超时；一调用最多接受一个工艺阶段规则。

各项时限在累计等待达到或超过门槛时成立，恰好相等也属于到期；不能把“超过”理解为必须再多等一个扫描。进入阶段的扫描不计入新阶段等待，从下一调用开始累加 CycleMs；没有阶段变化的事件确认不清等待时间。各阶段不得串用计时。所有输出在调用末尾按已接受事件和同一采样输入完整更新。

每个扫描都观察启动沿，包括故障和恢复扫描。未被接受的启动不排队，保持按下不能在恢复后自行开始。新故障不能在同一扫描被复位；完成交接和新启动也不能合并为同一调用。累计合格/拒收计数仅在相应完成阶段被新进入时加一，交接及人工复位不清零。REAL 阈值按 binary32 最近偶数舍入解释，DINT 运算遵循有符号32位模语义。
