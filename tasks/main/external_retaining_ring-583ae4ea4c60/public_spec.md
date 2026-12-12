## R01 交付与接口

编写 IEC 61131-3 ST 功能块 DUT。仅提交完整 ST，注释使用 (* ... *)，不包含 PROGRAM、CONFIGURATION、内联 C 或厂商专有语法。内部变量、辅助块、阶段表示和存储布局自由，标识符不得与 IEC 类型、内置函数产生大小写不敏感重名。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、ClampOpen、ClampClosed、MandrelHome、MandrelDocked、MandrelToolingOK、FeederHome、FeederOut、PusherHome、RingOnMandrel、SingleRing、RingSeated、GaugeHome、GaugeSeated、GaugeDone、DriveReady、DriveAlarm。DINT 输入 CycleMs，单位 ms。REAL 输入 PushMm、ForceN、SeatedGapMm。

DINT 输出：StateCode、FaultCode、GoodCount、RejectCount。BOOL 输出：Busy、CycleDone、Fault、ClampCloseCmd、ClampOpenCmd、DockMandrelCmd、WithdrawMandrelCmd、FeedRingCmd、RetractFeederCmd、PushRingCmd、RetractPusherCmd、GaugeInsertCmd、GaugeMeasureCmd、GaugeRetractCmd、AbortCmd、QualityOK、QualityNOK。

## R02 设备分工与工艺背景

设备执行锥芯导向外挡圈自动入槽工艺：夹轴及锥芯对接 → 送料指送单只挡圈 → 送料指退回 → 推套沿锥芯扩圈入槽 → 推套与锥芯退出 → 就位检测及分流。

SafetyOK 是外部独立保护系统许可；监督动作请求不等于执行器真实动作反馈。机械保持、独立联锁、驱动内部闭环及化学/热力过程的实体安全由外部系统承担。本任务只评价规定的接口轨迹，不表示现场安全认证。

## R03 初值与扫描语义

新实例从等待阶段（HMI 码 0）开始，故障码和计数为零。公开 HMI 码固定为：等待 0、夹紧 10、对接 20、送料 30、送料退回 35、推入 40、推套退回 50、锥芯退出 60、测头进入 70、测量 75、测头退出 80、松夹分流 85、合格完成 90、拒收完成 91、锁存故障 999。

每次调用最多推进一个正常工序，所有动作和状态输出反映本次调用结束时的阶段。新进入工序的调用不计入该工序后续等待时间；从下一次调用累计 CycleMs。等待、完成和故障没有工序超时。内部变量名称、计时和边沿存储方式不属于公开接口。

## R04 新周期启动

只在等待阶段接受新的 StartCmd 上升沿，同时要求 AutoMode、WorkpiecePresent、ClampOpen、MandrelHome、PusherHome、FeederHome、GaugeHome 成立，且 GaugeDone、RingOnMandrel 均不成立。全局故障仍优先。未满足条件的启动不排队，持续按住不重复触发；在故障或恢复中按住的启动也必须释放后再按才能开始。

## R05 工艺过程与历史记忆

接受周期后进入夹紧阶段，收到 ClampClosed 才进入对接阶段。对接阶段收到 MandrelDocked 进入送料阶段。送料阶段需同时满足 FeederOut、RingOnMandrel、SingleRing 才进入送料退回阶段。送料退回阶段收到 FeederHome 进入推入阶段。

推入阶段涉及扩圈过程的历史记忆：
1. 若 PushMm ≥ 12.0 且此前未记录“扩圈完成”，则接受进入推套退回阶段，并记录“已转移”。
2. 若 PushMm ≥ 12.0 且已记录“扩圈完成”，则接受进入推套退回阶段。
3. 若 3.0 ≤ PushMm ≤ 6.0 且未记录“扩圈完成”，则保持推入阶段，并记录“扩圈完成”。

推套退回阶段收到 PusherHome 进入锥芯退出阶段。锥芯退出阶段收到 MandrelHome 进入测头进入阶段。

测头进入阶段需同时满足 GaugeSeated 且非 GaugeDone 才进入测量阶段。测量阶段需同时满足 GaugeDone、RingSeated、SeatedGapMm ≤ 0.15、已记录“已转移”、已记录“扩圈完成”才进入测头退出阶段，并记录“合格”。若仅满足 GaugeDone 但不满足上述全部条件，也进入测头退出阶段（不记录“合格”）。

测头退出阶段需同时满足 GaugeHome 且非 GaugeDone 才进入松夹分流阶段。

松夹分流阶段：若 ClampOpen 且已记录“合格”，进入合格完成阶段（90）；若仅 ClampOpen，进入拒收完成阶段（91）。

## R06 完成交接

合格完成阶段（90）和拒收完成阶段（91）均需 CycleAck 且 WorkpiecePresent 为假才回等待阶段。GoodCount 只在进入合格完成阶段时增加一次，RejectCount 只在进入拒收完成阶段时增加一次。持续完成不得重复增加。确认调用不同时接受新周期。计数不因确认或故障复位清零。

## R07 动作输出逻辑

ClampCloseCmd 在夹紧、对接、送料、送料退回、推入、推套退回、锥芯退出、测头进入、测量、测头退出阶段为真，其他阶段为假。

ClampOpenCmd 仅在松夹分流阶段且 MandrelHome、PusherHome、FeederHome、GaugeHome 均为真时发出。

DockMandrelCmd 仅在对接阶段且 ClampClosed、PusherHome、FeederHome、GaugeHome 均为真时发出。

WithdrawMandrelCmd 仅在锥芯退出阶段且 PusherHome、FeederHome、GaugeHome 均为真时发出。

FeedRingCmd 仅在送料阶段且 MandrelDocked、PusherHome、GaugeHome 均为真时发出。

RetractFeederCmd 仅在送料退回阶段且 PusherHome 为真时发出。

PushRingCmd 仅在推入阶段且 MandrelDocked、FeederHome、ClampClosed、GaugeHome 均为真时发出。

RetractPusherCmd 仅在推套退回阶段且 MandrelDocked、FeederHome 均为真时发出。

GaugeInsertCmd 仅在测头进入阶段且 MandrelHome、PusherHome、FeederHome、ClampClosed 均为真时发出。

GaugeMeasureCmd 仅在测量阶段且 GaugeSeated、MandrelHome、PusherHome 均为真时发出。

GaugeRetractCmd 仅在测头退出阶段且 MandrelHome、PusherHome 均为真时发出。

AbortCmd 仅在锁存故障时为真。QualityOK 仅在合格完成阶段为真。QualityNOK 仅在拒收完成阶段为真。未要求的 BOOL 动作每次都写 FALSE，不能保留旧命令。

## R08 工序时限

夹紧、对接、送料、送料退回、推入、推套退回、锥芯退出、测头进入、测量、测头退出、松夹分流各允许等待 3000 ms，超时代码依次为 110、120、130、135、140、150、160、170、175、180、185。累计到达或超过时限且没有该阶段正常完成反馈时锁存超时；正常反馈恰在时限调用到达时先接受反馈。不同工序不串算时间，全局故障先于正常反馈和超时。

## R09 全局诊断顺序

若调用开始时还未处于锁存故障，按调用开始时的阶段和当前采样输入依次检查，第一项成立即锁存，当前扫描不再正常推进：

1. SafetyOK 为假：1。
2. 周期工序执行中 StopCmd 为真（阶段不属于 0、90、91）：2。
3. 周期工序执行中 AutoMode 为假（阶段不属于 0、90、91）：3。
4. CycleMs 不在 1–100 ms（含边界）：4。
5. PushMm 为 NaN 或正负无穷：900。
6. ForceN 为 NaN 或正负无穷：901。
7. SeatedGapMm 为 NaN 或正负无穷：902。
8. DriveReady 为假、DriveAlarm 为真或 MandrelToolingOK 为假：5。
9. 以下任一矛盾反馈成立：ClampOpen 与 ClampClosed 同时为真；MandrelHome 与 MandrelDocked 同时为真；FeederHome 与 FeederOut 同时为真；GaugeHome 与 GaugeSeated 同时为真：10。
10. 阶段属于 20、30、35、40、50、60、70、75、80 且 ClampClosed 为假：11。
11. 阶段属于 10、20、30、35、40、50、60、70、75、80 且 WorkpiecePresent 为假：12。
12. 阶段属于 30、35、40、50 且 MandrelDocked 为假：13。
13. 阶段属于 10、20、30、35、60、70、75、80、85、90、91 且 PusherHome 为假：14。
14. 阶段属于 10、20、40、50、60、70、75、80、85 且 FeederHome 为假：15。
15. 阶段属于 10、20、30、35、40、50、60 且 GaugeHome 为假：16。
16. 阶段属于 70、75、80、85、90、91 且 MandrelHome 为假：17。
17. 阶段等于 35 且（RingOnMandrel 为假或 SingleRing 为假）：18。
18. 阶段等于 40 且 PushMm < 12.0 且 RingOnMandrel 为假：19。
19. 阶段属于 10、20、30、35、40、50、60、70 且 GaugeDone 为真：20。
20. 阶段等于 75 且 GaugeSeated 为假：21。
21. PushMm < 0.0 或 PushMm > 12.3 或 ForceN < 0.0 或 ForceN > 500.0 或 SeatedGapMm < 0.0：22。
22. 阶段等于 40 且 3.0 ≤ PushMm ≤ 6.0 且（ForceN < 80.0 或 ForceN > 250.0）：23。

## R10 故障保持

保持首个 FaultCode，后续诊断不覆盖。故障中 AbortCmd 为真，夹紧、松夹和加工请求输出为假；不由 PLC 发起自动退丝、松夹或重新加工。发生新故障的同一次调用，即使 ResetCmd 同时为真也不能立刻清除该故障。

## R11 外部恢复

只在调用开始已经处于锁存故障时接受人工复位。ResetCmd 必须成立，并且以下条件必须全部按所列逻辑满足：（（SafetyOK成立，并且DriveReady成立，并且DriveAlarm不成立，并且MandrelToolingOK成立，并且ClampOpen成立，并且ClampClosed不成立，并且MandrelHome成立，并且MandrelDocked不成立，并且FeederHome成立，并且FeederOut不成立，并且PusherHome成立，并且GaugeHome成立，并且GaugeSeated不成立，并且GaugeDone不成立，并且RingOnMandrel不成立），并且PushMm为有限 binary32 数，并且ForceN为有限 binary32 数，并且SeatedGapMm为有限 binary32 数）。满足时清除故障码，返回 轴槽、定位及匹配锥套准备完毕（HMI 0）。不额外增加其他输入条件；条件不满足则保持原故障。

有效复位将本周期的事件历史恢复为尚未发生，本批计量值和进度记录恢复为零；累计 GoodCount、RejectCount 保留。本次恢复调用不再处理正常工序或新启动，启动沿仍被观察并消耗。后续非故障调用重新按全局诊断规则检查，非法周期或测量输入不因前次成功恢复而永久豁免。

## R12 状态、数值和互锁约定

Busy 只表示上述周期工序（阶段不属于 0、90、91、999）；CycleDone 只在完成（90、91）；Fault 只在锁存故障（999）；FaultCode 在无故障时为零。StateCode、计数及全部输出每次完整更新。

REAL 使用 IEEE 754 binary32，按最近值、偶数舍入；包含 NaN、正负无穷、正负零及次正规数，不用 LREAL 或快速浮点替代。DINT 按有符号 32 位模运算。夹紧与松夹不得同时请求；推入必须有锥芯对接、送料退回、夹紧和测头回位；松夹必须有锥芯回位、推套回位、送料回位和测头回位。

## R98 扫描与边界的共同约定

新实例从等待阶段开始，故障码、累计计数和本批数值记录为零，本周期事件历史均为尚未发生。每个调用只使用一次采样输入。开始时已故障则只处理所列恢复条件；否则先按故障列表的先后顺序锁存第一个全局诊断，命中时不再正常推进。未发生全局故障才处理正常工艺，正常完成反馈或已规定的质量判定优先于同阶段等待超时；一调用最多接受一个工艺阶段规则。

各项时限在累计等待达到或超过门槛时成立，恰好相等也属于到期；不能把“超过”理解为必须再多等一个扫描。进入阶段的扫描不计入新阶段等待，从下一调用开始累加 CycleMs；没有阶段变化的事件确认不清等待时间。各阶段不得串用计时。所有输出在调用末尾按已接受事件和同一采样输入完整更新。

每个扫描都观察启动沿，包括故障和恢复扫描。未被接受的启动不排队，保持按下不能在恢复后自行开始。新故障不能在同一扫描被复位；完成交接和新启动也不能合并为同一调用。累计合格/拒收计数仅在相应完成阶段被新进入时加一，交接及人工复位不清零。REAL 阈值按 binary32 最近偶数舍入解释，DINT 运算遵循有符号32位模语义。
