## R01 交付与接口

编写 IEC 61131-3 ST 功能块 DUT。仅提交完整 ST，注释使用 (* ... *)，不包含 PROGRAM、CONFIGURATION、内联 C 或厂商专有语法。内部变量、辅助块、阶段表示和存储布局自由，标识符不得与 IEC 类型、内置函数产生大小写不敏感重名。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、AirOK、ClampClosed、ClampOpen、HeadTop、SpindleAtSpeed、SpindleStopped、SpindleOriented、ShiftClear、ShiftCentered、DriveAlarm。DINT 输入 CycleMs，单位 ms。REAL 输入 DepthMm，单位 mm。

DINT 输出：StateCode、FaultCode、GoodCount、RejectCount。BOOL 输出：Busy、CycleDone、Fault、ClampCloseCmd、ClampOpenCmd、SpindleRun、SpindleOrientCmd、FeedDown、FeedUp、ShiftOutCmd、CenterCmd。REAL 输出：DepthSetpointMm。

## R02 设备分工与工艺背景

本任务描述定向让刀精镗与孔壁保护退刀单元。工艺顺序为：精镗进给至孔底、孔底短暂停留、停止主轴、主轴定向、横向让刀离开孔壁、保持定向退出孔、孔外恢复中心线、松夹。SafetyOK 来自独立保护系统，本任务不实现安全控制器。机械保持、独立联锁、驱动内部闭环由外部系统承担，PLC 仅负责工艺逻辑监督、动作请求及状态握手。监督动作请求不等于执行器真实动作反馈。

## R03 初值与扫描语义

新实例从等待及装件条件确认阶段（StateCode 0）开始，故障码和累计计数为零，本周期尚未完成切削。公开 HMI 码固定为：等待及装件条件确认 0、夹紧工件 10、主轴加速 20、镗削进给至孔底 30、孔底停留 40、等待主轴停止 50、主轴定向 60、横向让刀 70、保持定向退出孔 80、孔外恢复中心线 100、松夹 110、完成并等待取件 90、锁存故障 999。91 为保留拒收码，本任务不得主动进入，RejectCount 保持零。阶段码是固定的公开 HMI 值，不要求按数值递增。

每次调用最多推进一个正常工序，所有动作和状态输出反映本次调用结束时的阶段。新进入工序的调用不计入该工序后续等待时间；从下一次调用累计 CycleMs。等待、完成和故障没有工序超时。内部变量名称、计时、边沿及工艺历史的存储方式不属于公开接口。

## R04 新周期启动与装件条件

只在等待阶段 0 接受新的 StartCmd 上升沿，同时要求 AutoMode、WorkpiecePresent、ClampOpen、HeadTop、ShiftCentered、SpindleStopped 成立，并且没有优先的全局故障。接受启动后直接进入夹紧阶段 10，清除上一周期完成切削的历史。未满足条件的启动不排队，持续按住不重复触发；在故障或恢复中按住的启动也必须释放后再按才能开始。

## R05 夹紧与主轴加速

夹紧阶段 10 收到 ClampClosed 后进入主轴加速阶段 20。主轴加速阶段 20 收到 SpindleAtSpeed 后进入镗削进给阶段 30。夹紧和主轴加速各允许等待 3000 ms，超时代码依次为 110、120。累计达到或超过时限且没有该阶段正常完成反馈时锁存超时；没有全局故障时，正常反馈优先于同扫描超时。

## R06 镗削进给与孔底停留

镗削进给阶段 30 中，DepthMm 大于或等于 12.0 mm 时进入孔底停留阶段 40。孔底停留阶段 40 累计等待达到或超过 300 ms 时，记录本周期已经完成切削并进入等待主轴停止阶段 50。该历史保持到接受新周期或完成有效人工复位；当前深度随后变化不能撤销已经接受的完成事件。

镗削进给和孔底停留各设 3000 ms 后备等待上限，超时代码依次为 130、140。正常完成条件优先于同扫描超时，因此孔底停留达到 300 ms 时正常离开，不应继续等待到后备上限。全局故障始终先处理。

## R07 主轴停止与定向

等待主轴停止阶段 50 收到 SpindleStopped 后进入主轴定向阶段 60。主轴定向阶段 60 收到 SpindleOriented 后进入横向让刀阶段 70。两个阶段各允许等待 3000 ms，超时代码依次为 150、160。累计达到或超过时限而没有正常反馈时锁存超时；正常反馈优先于同扫描超时，全局故障仍先处理。

## R08 横向让刀与退出

横向让刀阶段 70 收到 ShiftClear 后进入保持定向退出孔阶段 80。退出孔阶段 80 收到 HeadTop 后进入孔外恢复中心线阶段 100。两个阶段各允许等待 3000 ms，超时代码依次为 170、180。累计达到或超过时限而没有正常反馈时锁存超时；正常反馈优先于同扫描超时，全局故障仍先处理。

## R09 恢复中心线与松夹

孔外恢复中心线阶段 100 收到 ShiftCentered 后进入松夹阶段 110。松夹阶段 110 中，只有 ClampOpen 成立且本周期已经记录完成切削，才进入完成并等待取件阶段 90；不能只凭当前深度或松夹反馈跳过切削完成历史。回中和松夹各允许等待 3000 ms，超时代码依次为 200、210。累计达到或超过时限而没有正常完成条件时锁存超时；正常完成优先于同扫描超时，全局故障仍先处理。

## R10 完成交接

等待取件阶段（StateCode 90）需 CycleAck 且 WorkpiecePresent 为假才回等待阶段（StateCode 0）。确认调用不同时接受新周期。GoodCount 只在进入完成阶段 90 时增加一次，持续完成不得重复增加。计数不因确认或故障复位清零。

## R11 工艺指令与输出

DepthSetpointMm 始终为 12.0 mm，包括等待、完成和故障。

ClampCloseCmd 在夹紧、主轴加速、镗削进给、孔底停留、等待主轴停止、主轴定向、横向让刀、保持定向退出、恢复中心线阶段为真；ClampOpenCmd 仅在松夹完成阶段且 HeadTop、ShiftCentered、SpindleStopped 为真时发出。

SpindleRun 在主轴加速、镗削进给、孔底停留阶段为真；SpindleOrientCmd 在主轴定向、横向让刀、保持定向退出阶段且 SpindleStopped 为真时发出。

FeedDown 仅在镗削进给阶段为真；FeedUp 仅在保持定向退出阶段且 ShiftClear、SpindleOriented、SpindleStopped 为真时发出。

ShiftOutCmd 在横向让刀、保持定向退出阶段且 SpindleStopped、SpindleOriented 为真时发出；CenterCmd 仅在恢复中心线阶段且 HeadTop、SpindleStopped 为真时发出。

未要求的 BOOL 动作每次都写 FALSE，不能保留旧命令。

## R12 全局诊断顺序

若调用开始时还未处于锁存故障，按调用开始时的阶段和当前采样输入依次检查，第一项成立即锁存，当前扫描不再正常推进：

1. SafetyOK 为假：1。
2. 周期工序执行中 StopCmd 为真：2；等待或完成不触发此项。
3. 周期工序执行中 AutoMode 为假：3；等待或完成不触发此项。
4. CycleMs 不在 1–100 ms（含边界）：4。
5. DepthMm 为 NaN 或正负无穷：900。
6. AirOK 为假：5。
7. ClampClosed 与 ClampOpen 同时为真：6。
8. SpindleAtSpeed 与 SpindleStopped 同时为真：10。
9. ShiftClear 与 ShiftCentered 同时为真：11。
10. DriveAlarm 为真：12。
11. 主轴加速、镗削进给、孔底停留、等待主轴停止、主轴定向、横向让刀、保持定向退出、恢复中心线期间 ClampClosed 为假：13。
12. 夹紧、主轴加速、镗削进给、孔底停留、等待主轴停止、主轴定向、横向让刀、保持定向退出、恢复中心线期间 WorkpiecePresent 为假：14。
13. 镗削进给、孔底停留期间 SpindleAtSpeed 为假：15。
14. 主轴加速、镗削进给、孔底停留、等待主轴停止、主轴定向期间 ShiftCentered 为假：16。
15. 主轴定向、横向让刀、保持定向退出、恢复中心线期间 SpindleStopped 为假：17。
16. 横向让刀、保持定向退出期间 SpindleOriented 为假：18。
17. 保持定向退出期间 ShiftClear 为假：19。
18. 恢复中心线、松夹完成期间 HeadTop 为假：20。
19. DepthMm 小于 -0.5 或大于 13.0：21。

## R13 故障保持

保持首个 FaultCode，后续诊断不覆盖。故障中 ClampCloseCmd、ClampOpenCmd、SpindleRun、SpindleOrientCmd、FeedDown、FeedUp、ShiftOutCmd、CenterCmd 均为假；DepthSetpointMm 仍按 R11 保持 12.0 mm，不因故障改为零。故障中不继续正常工序，不自动退孔、回中或松夹。发生新故障的同一次调用，即使 ResetCmd 同时为真也不能立刻清除该故障。

## R14 外部恢复

只在调用开始已经处于锁存故障时接受人工复位。ResetCmd 必须成立，并且以下条件必须全部按所列逻辑满足：（（SafetyOK成立，并且AirOK成立，并且DriveAlarm不成立，并且HeadTop成立，并且ShiftCentered成立，并且ShiftClear不成立，并且SpindleStopped成立，并且SpindleAtSpeed不成立，并且ClampOpen成立，并且ClampClosed不成立），并且DepthMm为有限 binary32 数）。满足时清除故障码，返回 精镗装件与轴原位确认（HMI 0）。不额外增加其他输入条件；条件不满足则保持原故障。

有效复位将本周期的事件历史恢复为尚未发生，本批计量值和进度记录恢复为零；累计 GoodCount、RejectCount 保留。本次恢复调用不再处理正常工序或新启动，启动沿仍被观察并消耗。后续非故障调用重新按全局诊断规则检查，非法周期或测量输入不因前次成功恢复而永久豁免。

## R15 状态、数值和互锁约定

Busy 只在活动阶段 10、20、30、40、50、60、70、80、100、110 成立；CycleDone 只在完成阶段 90 成立，91 保留且不可到达；Fault 只在999成立；FaultCode 在无故障时为零。StateCode、计数及全部输出每次完整更新。正常松夹阶段仍属于 Busy，不能将 Busy 为假作为松夹门槛。

REAL 使用 IEEE 754 binary32，按最近值、偶数舍入；包含 NaN、正负无穷、正负零及次正规数，不用 LREAL 或快速浮点替代。DINT 按有符号 32 位模运算。夹紧与松夹、进给与退出、让刀与回中各自不得同时请求。主轴运行必须有夹紧及工件在位；退出孔请求必须有让刀到位、主轴定向及主轴停止；松夹请求必须有 HeadTop、ShiftCentered、SpindleStopped。动作输出的精确阶段和门槛按 R11。

## R98 扫描与边界的共同约定

新实例从等待阶段开始，故障码、累计计数和本批数值记录为零，本周期事件历史均为尚未发生。每个调用只使用一次采样输入。开始时已故障则只处理所列恢复条件；否则先按故障列表的先后顺序锁存第一个全局诊断，命中时不再正常推进。未发生全局故障才处理正常工艺，正常完成反馈或已规定的质量判定优先于同阶段等待超时；一调用最多接受一个工艺阶段规则。

各项时限在累计等待达到或超过门槛时成立，恰好相等也属于到期；不能把“超过”理解为必须再多等一个扫描。进入阶段的扫描不计入新阶段等待，从下一调用开始累加 CycleMs；没有阶段变化的事件确认不清等待时间。各阶段不得串用计时。所有输出在调用末尾按已接受事件和同一采样输入完整更新。

每个扫描都观察启动沿，包括故障和恢复扫描。未被接受的启动不排队，保持按下不能在恢复后自行开始。新故障不能在同一扫描被复位；完成交接和新启动也不能合并为同一调用。累计合格/拒收计数仅在相应完成阶段被新进入时加一，交接及人工复位不清零。REAL 阈值按 binary32 最近偶数舍入解释，DINT 运算遵循有符号32位模语义。
