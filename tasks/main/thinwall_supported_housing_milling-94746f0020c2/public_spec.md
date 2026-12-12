## R01 交付与接口

编写 IEC 61131-3 ST 功能块 DUT。仅提交完整 ST，注释使用 (* ... *)，不包含 PROGRAM、CONFIGURATION、内联 C 或厂商专有语法。内部变量、辅助块、阶段表示和存储布局自由，标识符不得与 IEC 类型、内置函数产生大小写不敏感重名。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、AirOK、HydraulicReady、FixtureQualified、CapacityQualified、PartSeated、MainOpen、MainClosed、SupportRetracted、SupportContact、SupportLocked、SequenceValveReady、AuxOpen、AuxClosed、CNCReady、CNCBusy、CNCDone、CNCAlarm、ToolHome、SpindleStopped、CuttingMotion、RecordComplete、PathComplete、ProcessAccepted。

DINT 输入：CycleMs（单位 ms）、CNCRecipe。

REAL 输入：AdvanceForceN（单位 N）、SupportBar（单位 bar）、AuxBar（单位 bar）、DepthMm（单位 mm）、PeakLoadPct（单位 %）。

BOOL 输出：Busy、CycleDone、Fault、MainCloseCmd、MainOpenCmd、SupportAdvanceCmd、SupportLockCmd、SupportUnlockCmd、SupportRetractCmd、AuxCloseCmd、AuxOpenCmd、CNCExecute、CNCPermit、CNCAck、CNCAbort、QualityOK、QualityNOK、Quarantine。

DINT 输出：StateCode、FaultCode、GoodCount、RejectCount、CNCRequest。

SafetyOK 来自独立保护系统，本任务不实现安全控制器。监督动作请求不等于执行器真实动作反馈。机械保持、独立联锁、驱动内部闭环及化学/热力过程的实体安全由外部系统承担。本任务只评价规定的接口轨迹，不表示现场安全认证。

## R02 设备分工与工艺背景

本单元用于薄壁壳体的精密铣削。工艺顺序为：刚性基准定位主夹持 → 气动低力支承接触 → 液压锁紧并确认顺序阀压力 → 辅助摆动夹紧 → 新CNC铣削记录 → 退刀停转 → 先松辅助夹具 → 解锁并退支承 → 松主夹具分流。故障时保持载荷，不自动补铣。

CNC 控制器负责主轴、进给、路径执行及内部保护。PLC 负责夹具监督、压力/力监督及请求/应答握手。CNCExecute 是等待接收期间保持的请求电平，CNCBusy 表示控制器接收并执行，CNCDone 表示加工完成，ToolHome 表示刀具回到安全位置。夹具失电时机械保持，松夹需要独立命令。

## R03 初值与扫描语义

新实例从等待阶段（StateCode 0）开始，故障码和计数为零。公开 HMI 码固定为：等待 0、主夹紧 10、支承接触 20、支承锁紧 30、压力稳定确认 35、辅助夹紧 40、辅助压力稳定 45、请求CNC 50、等待CNC完成 60、确认CNC记录 65、等待退刀停转 70、松辅助夹具 75、解锁支承 80、退支承 85、松主夹具 88、合格完成 90、拒收完成 91、锁存故障 999。91 为拒收完成码，本任务可进入，RejectCount 在首次进入时增加一次。

每次调用最多推进一个正常工序，所有动作和状态输出反映本次调用结束时的阶段。新进入工序的调用不计入该工序后续等待时间；从下一次调用累计 CycleMs。等待、完成和故障没有工序超时。内部变量名称、计时和边沿存储方式不属于公开接口。

## R04 新周期启动

只在等待阶段（StateCode 0）接受新的 StartCmd 上升沿，同时要求 AutoMode、WorkpiecePresent、PartSeated、FixtureQualified、CapacityQualified、MainOpen、SupportRetracted、AuxOpen、CNCReady、ToolHome、SpindleStopped 成立，且 MainClosed、SupportContact、SupportLocked、AuxClosed、CNCBusy、CNCDone、CuttingMotion 均不成立。此外，AdvanceForceN 必须小于或等于 5.0，AuxBar 必须小于或等于 5.0。全局故障仍优先。未满足条件的启动不排队，持续按住不重复触发；在故障或恢复中按住的启动也必须释放后再按才能开始。

## R05 夹紧与支承过程

接受周期后进入主夹紧阶段（10），收到 MainClosed 且 MainOpen 为假、PartSeated 和 WorkpiecePresent 成立时，进入支承接触阶段（20）。此时记住主夹持已确认。

支承接触阶段（20）要求 SupportContact 成立、SupportRetracted 为假、AdvanceForceN 在 2.0 到 8.0 之间（含边界）。满足时进入支承锁紧阶段（30），并记住支承接触已确认。

支承锁紧阶段（30）要求 SupportContact 成立、SupportRetracted 为假、SupportLocked 成立、SupportBar 在 80.0 到 120.0 之间（含边界）、SequenceValveReady 成立。满足时进入压力稳定确认阶段（35）。

压力稳定确认阶段（35）要求上述锁紧条件持续成立，且在该阶段累计等待时间达到 200 ms。满足时进入辅助夹紧阶段（40），并记住支承已安全锁定。

## R06 辅助夹紧与加工握手

辅助夹紧阶段（40）要求 AuxClosed 成立、AuxOpen 为假、AuxBar 在 40.0 到 60.0 之间（含边界）。满足时进入辅助压力稳定阶段（45），并记住辅助夹紧已确认。

辅助压力稳定阶段（45）要求上述辅助夹紧条件持续成立，且在该阶段累计等待时间达到 200 ms。满足时进入请求CNC阶段（50）。

请求CNC阶段（50）发出 CNCExecute 请求，等待 CNCBusy 确认。收到 CNCBusy 后进入等待CNC完成阶段（60），并记住加工已启动。

等待CNC完成阶段（60）等待加工完成。完成必须同时满足 CNCDone 和非 CNCBusy。此外，需要检查加工记录：
- 若 PathComplete 和 ProcessAccepted 成立，且 DepthMm 在 2.0 到 2.1 之间（含边界），PeakLoadPct 小于或等于 70.0，则视为合格记录，进入确认CNC记录阶段（65），并记住加工结果已确认和加工合格。
- 若 CNCDone 和非 CNCBusy 成立，但不满足上述合格条件，则进入确认CNC记录阶段（65），并记住加工结果已确认和拒收已锁存。

确认CNC记录阶段（65）发出 CNCAck 确认，等待 CNCReady 且 CNCBusy 和 CNCDone 均为假。满足时进入等待退刀停转阶段（70）。

## R07 退刀与卸载过程

等待退刀停转阶段（70）要求 ToolHome、SpindleStopped 成立，且 CuttingMotion 为假。满足时进入松辅助夹具阶段（75），并记住刀具已回位。

松辅助夹具阶段（75）发出 AuxOpenCmd，等待 AuxOpen 成立、AuxClosed 为假、AuxBar 小于或等于 5.0。满足时进入解锁支承阶段（80），并记住辅助夹具已释放。

解锁支承阶段（80）发出 SupportUnlockCmd，等待 SupportLocked 为假、SupportBar 小于或等于 5.0。满足时进入退支承阶段（85），并记住支承已释放。

退支承阶段（85）发出 SupportRetractCmd，等待 SupportRetracted 成立、SupportContact 为假。满足时进入松主夹具阶段（88），并记住支承已撤回。

松主夹具阶段（88）发出 MainOpenCmd，等待 MainOpen 成立、MainClosed 为假。此时根据加工结果分流：
- 若拒收已锁存，进入拒收完成阶段（91）。
- 若加工合格且拒收未锁存，进入合格完成阶段（90）。

## R08 完成与交接

合格完成阶段（90）和拒收完成阶段（91）均需 CycleAck 且 WorkpiecePresent 为假才回等待阶段（0）。确认调用不同时接受新周期。GoodCount 只在首次进入合格完成阶段时增加一次，RejectCount 只在首次进入拒收完成阶段时增加一次。持续完成不得重复增加。计数不因确认或故障复位清零。

## R09 工艺指令与输出

CNCRequest 始终为 28。

MainCloseCmd 在主夹紧（10）、支承接触（20）、支承锁紧（30）、压力稳定确认（35）、辅助夹紧（40）、辅助压力稳定（45）、请求CNC（50）、等待CNC完成（60）、确认CNC记录（65）、等待退刀停转（70）、松辅助夹具（75）、解锁支承（80）、退支承（85）阶段为真。

MainOpenCmd 仅在松主夹具阶段（88）且 ToolHome、SpindleStopped 成立、CuttingMotion 为假、CNCReady 成立、CNCBusy 和 CNCDone 为假、AuxOpen 成立、AuxClosed 为假、AuxBar 小于或等于 5.0、SupportRetracted 成立、SupportContact 为假、SupportLocked 为假、SupportBar 小于或等于 5.0 时发出。

SupportAdvanceCmd 在支承接触（20）、支承锁紧（30）、压力稳定确认（35）、辅助夹紧（40）、辅助压力稳定（45）、请求CNC（50）、等待CNC完成（60）、确认CNC记录（65）、等待退刀停转（70）、松辅助夹具（75）、解锁支承（80）阶段为真。

SupportLockCmd 在支承锁紧（30）、压力稳定确认（35）、辅助夹紧（40）、辅助压力稳定（45）、请求CNC（50）、等待CNC完成（60）、确认CNC记录（65）、等待退刀停转（70）、松辅助夹具（75）阶段，且 MainClosed 成立、MainOpen 为假、PartSeated 和 WorkpiecePresent 成立时发出。

SupportUnlockCmd 仅在解锁支承阶段（80）且 MainClosed 成立、MainOpen 为假、PartSeated 和 WorkpiecePresent 成立、ToolHome 和 SpindleStopped 成立、CuttingMotion 为假、CNCReady 成立、CNCBusy 和 CNCDone 为假、AuxOpen 成立、AuxClosed 为假、AuxBar 小于或等于 5.0 时发出。

SupportRetractCmd 仅在退支承阶段（85）且 MainClosed 成立、MainOpen 为假、PartSeated 和 WorkpiecePresent 成立、ToolHome 和 SpindleStopped 成立、CuttingMotion 为假、SupportLocked 为假、SupportBar 小于或等于 5.0、AuxOpen 成立、AuxClosed 为假、AuxBar 小于或等于 5.0 时发出。

AuxCloseCmd 在辅助夹紧（40）、辅助压力稳定（45）、请求CNC（50）、等待CNC完成（60）、确认CNC记录（65）、等待退刀停转（70）阶段，且 MainClosed 成立、MainOpen 为假、PartSeated 和 WorkpiecePresent 成立、SupportContact 成立、SupportRetracted 为假、SupportLocked 成立、SupportBar 在 80.0 到 120.0 之间、SequenceValveReady 成立时发出。

AuxOpenCmd 仅在松辅助夹具阶段（75）且 MainClosed 成立、MainOpen 为假、PartSeated 和 WorkpiecePresent 成立、SupportContact 成立、SupportRetracted 为假、SupportLocked 成立、SupportBar 在 80.0 到 120.0 之间、SequenceValveReady 成立、ToolHome 和 SpindleStopped 成立、CuttingMotion 为假、CNCReady 成立、CNCBusy 和 CNCDone 为假时发出。

CNCExecute 仅在请求CNC阶段（50）且 MainClosed 成立、MainOpen 为假、PartSeated 和 WorkpiecePresent 成立、SupportContact 成立、SupportRetracted 为假、SupportLocked 成立、SupportBar 在 80.0 到 120.0 之间、SequenceValveReady 成立、AuxClosed 成立、AuxOpen 为假、AuxBar 在 40.0 到 60.0 之间、ToolHome 和 SpindleStopped 成立、CuttingMotion 为假时发出。

CNCPermit 在请求CNC（50）和等待CNC完成（60）阶段，且 MainClosed 成立、MainOpen 为假、PartSeated 和 WorkpiecePresent 成立、SupportContact 成立、SupportRetracted 为假、SupportLocked 成立、SupportBar 在 80.0 到 120.0 之间、SequenceValveReady 成立、AuxClosed 成立、AuxOpen 为假、AuxBar 在 40.0 到 60.0 之间时发出。

CNCAck 仅在确认CNC记录阶段（65）为真。

CNCAbort 仅在锁存故障（999）时为真。

QualityOK 仅在合格完成阶段（90）为真。

QualityNOK 仅在拒收完成阶段（91）为真。

Quarantine 在拒收已锁存或（锁存故障且加工已启动）时为真。

未要求的 BOOL 动作每次都写 FALSE，不能保留旧命令。

## R10 工序时限

主夹紧（10）、支承接触（20）、支承锁紧（30）、压力稳定确认（35）、辅助夹紧（40）、辅助压力稳定（45）、请求CNC（50）、等待CNC完成（60）、确认CNC记录（65）、等待退刀停转（70）、松辅助夹具（75）、解锁支承（80）、退支承（85）、松主夹具（88）各允许等待 5000 ms，超时代码依次为 110、120、130、135、140、145、150、160、165、170、175、180、185、188。累计到达或超过时限且没有该阶段正常完成反馈时锁存超时；正常反馈恰在时限调用到达时先接受反馈。不同工序不串算时间，全局故障先于正常反馈和超时。

## R11 全局诊断顺序

若调用开始时还未处于锁存故障，按调用开始时的阶段和当前采样输入依次检查，第一项成立即锁存，当前扫描不再正常推进：

1. SafetyOK 为假：1。
2. 周期工序执行中 StopCmd 为真：2；等待或完成不触发此项。
3. 周期工序执行中 AutoMode 为假：3；等待或完成不触发此项。
4. CycleMs 不在 1–100 ms（含边界）：4。
5. AdvanceForceN 为 NaN 或正负无穷：900。
6. SupportBar 为 NaN 或正负无穷：901。
7. AuxBar 为 NaN 或正负无穷：902。
8. DepthMm 为 NaN 或正负无穷：903。
9. PeakLoadPct 为 NaN 或正负无穷：904。
10. AirOK 为假、HydraulicReady 为假或 CNCAlarm 为真：5。
11. MainOpen 与 MainClosed 同时为真、AuxOpen 与 AuxClosed 同时为真、或 SupportRetracted 与 SupportContact 同时为真：6。
12. 在主夹紧至松主夹具阶段（10-88），WorkpiecePresent、PartSeated、FixtureQualified 或 CapacityQualified 任一为假：7。
13. 在支承接触至退支承阶段（20-85），MainClosed 为假：8。
14. 在支承锁紧至解锁支承阶段（30-80），SupportContact 为假或 SupportRetracted 为真：9。
15. 在支承锁紧和压力稳定确认阶段（30、35），AdvanceForceN 小于 2.0 或大于 8.0：10。
16. 在压力稳定确认至等待退刀停转阶段（35-75），SupportContact 为假、SupportRetracted 为真、SupportLocked 为假、SupportBar 不在 80.0-120.0 之间或 SequenceValveReady 为假：11。
17. 在辅助压力稳定至等待退刀停转阶段（45-70），AuxClosed 为假、AuxOpen 为真或 AuxBar 不在 40.0-60.0 之间：12。
18. 在等待、主夹紧、支承接触、压力稳定确认、解锁支承、退支承、松主夹具、合格完成、拒收完成阶段（0,10,20,35,80,85,88,90,91），AuxOpen 为假、AuxClosed 为真或 AuxBar 大于 5.0：13。
19. 在退支承、松主夹具、合格完成、拒收完成阶段（85,88,90,91），SupportLocked 为真或 SupportBar 大于 5.0：14。
20. 在等待、主夹紧、支承接触、压力稳定确认、辅助夹紧、辅助压力稳定、松辅助夹具、解锁支承、退支承、松主夹具、合格完成、拒收完成阶段（0,10,20,35,40,45,75,80,85,88,90,91），ToolHome 为假、SpindleStopped 为假或 CuttingMotion 为真：15。
21. CNCBusy 和 CNCDone 同时为真：16。
22. CNCBusy 为真且不在请求CNC、等待CNC完成、确认CNC记录阶段（50,60,65）：17。
23. CNCDone 为真且不在等待CNC完成、确认CNC记录阶段（60,65）：18。
24. 在等待CNC完成阶段（60），CNCBusy 和 CNCDone 均为假：19。
25. 在等待CNC完成、确认CNC记录阶段（60,65），CNCDone 为真且 CNCRecipe 不等于 28 或 RecordComplete 为假：20。
26. 不在请求CNC、等待CNC完成、确认CNC记录、锁存故障阶段（50,60,65,999），且 CNCReady 为假、CNCBusy 为真或 CNCDone 为真：21。
27. AdvanceForceN 小于 0.0 或大于 12.0、SupportBar 小于 0.0 或大于 150.0、AuxBar 小于 0.0 或大于 80.0：22。
28. DepthMm 小于 0.0 或大于 5.0、PeakLoadPct 小于 0.0 或大于 95.0：23。

## R12 故障保持

保持首个 FaultCode，后续诊断不覆盖。故障中 CNCAbort 为真，夹紧、松夹和加工请求输出为假，速度及进给指令为零；不由 PLC 发起自动退丝、松夹或重新加工。发生新故障的同一次调用，即使 ResetCmd 同时为真也不能立刻清除该故障。

## R13 外部恢复

只在调用开始已经处于锁存故障时接受人工复位。ResetCmd 必须成立，并且以下条件必须全部按所列逻辑满足：（（SafetyOK成立，并且AirOK成立，并且HydraulicReady成立，并且CNCAlarm不成立，并且WorkpiecePresent不成立，并且MainOpen成立，并且MainClosed不成立，并且AuxOpen成立，并且AuxClosed不成立，并且AuxBar不大于5.0，并且SupportRetracted成立，并且SupportContact不成立，并且SupportLocked不成立，并且SupportBar不大于5.0，并且CNCReady成立，并且CNCBusy不成立，并且CNCDone不成立，并且ToolHome成立，并且SpindleStopped成立，并且CuttingMotion不成立），并且AdvanceForceN为有限 binary32 数，并且SupportBar为有限 binary32 数，并且AuxBar为有限 binary32 数，并且DepthMm为有限 binary32 数，并且PeakLoadPct为有限 binary32 数）。满足时清除故障码，返回 薄壁壳体落在刚性基准，主夹紧点位于加强筋；浮动支承和辅助摆动夹具均清空（HMI 0）。不额外增加其他输入条件；条件不满足则保持原故障。

有效复位将本周期的事件历史恢复为尚未发生，本批计量值和进度记录恢复为零；累计 GoodCount、RejectCount 保留。本次恢复调用不再处理正常工序或新启动，启动沿仍被观察并消耗。后续非故障调用重新按全局诊断规则检查，非法周期或测量输入不因前次成功恢复而永久豁免。

## R14 状态、数值和互锁约定

Busy 只表示上述周期工序（10-88）；CycleDone 只在合格完成（90）或拒收完成（91）；Fault 只在锁存故障（999）；FaultCode 在无故障时为零。StateCode、计数及全部输出每次完整更新。

REAL 使用 IEEE 754 binary32，按最近值、偶数舍入；包含 NaN、正负无穷、正负零及次正规数，不用 LREAL 或快速浮点替代。DINT 按有符号 32 位模运算。夹紧与松夹不得同时请求；CNCExecute 必须有主夹紧、工件在位、支承锁紧和辅助夹紧；松夹必须有刀具回位且加工非 Busy。

## R98 扫描与边界的共同约定

新实例从等待阶段开始，故障码、累计计数和本批数值记录为零，本周期事件历史均为尚未发生。每个调用只使用一次采样输入。开始时已故障则只处理所列恢复条件；否则先按故障列表的先后顺序锁存第一个全局诊断，命中时不再正常推进。未发生全局故障才处理正常工艺，正常完成反馈或已规定的质量判定优先于同阶段等待超时；一调用最多接受一个工艺阶段规则。

各项时限在累计等待达到或超过门槛时成立，恰好相等也属于到期；不能把“超过”理解为必须再多等一个扫描。进入阶段的扫描不计入新阶段等待，从下一调用开始累加 CycleMs；没有阶段变化的事件确认不清等待时间。各阶段不得串用计时。所有输出在调用末尾按已接受事件和同一采样输入完整更新。

每个扫描都观察启动沿，包括故障和恢复扫描。未被接受的启动不排队，保持按下不能在恢复后自行开始。新故障不能在同一扫描被复位；完成交接和新启动也不能合并为同一调用。累计合格/拒收计数仅在相应完成阶段被新进入时加一，交接及人工复位不清零。REAL 阈值按 binary32 最近偶数舍入解释，DINT 运算遵循有符号32位模语义。
