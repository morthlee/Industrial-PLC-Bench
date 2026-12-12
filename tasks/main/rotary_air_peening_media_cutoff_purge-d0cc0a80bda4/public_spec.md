## R01 交付与接口

编写 IEC 61131-3 ST 功能块 DUT。仅提交完整 ST，注释使用 (* ... *)，不包含 PROGRAM、CONFIGURATION、内联 C 或厂商专有函数。内部变量、辅助块、阶段表示和存储布局自由，标识符不得与 IEC 类型、内置函数产生大小写不敏感重名。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、FixtureLocated、MediaQualified、RecipeQualified、DoorClosed、DoorOpen、DoorLocked、ExtractionReady、ExtractionFlowOK、AirValveClosed、MediaValveClosed、DriveStopped、RotationProgramDone、HoseHealthy、IndependentUnlockPermit、RecoveredEmpty。

DINT 输入：CycleMs，单位 ms。

REAL 输入：PressureMPa（单位 MPa）、MediaKgMin（单位 kg/min）、RotationRPM（单位 rpm）。

BOOL 输出：Busy、CycleDone、Fault、LockCmd、ExtractCmd、RotateCmd、AirCmd、MediaCmd、CoverageEnable、UnlockCmd、ContainmentHold、AbortRequest、ProcessRecordReady、Quarantine。

DINT 输出：StateCode、FaultCode、GoodCount、RejectCount。

SafetyOK 是外部独立保护系统许可；监督动作请求不等于执行器真实动作反馈。机械保持、独立联锁、驱动内部闭环及化学/热力过程的实体安全由外部系统承担。本任务只评价规定的接口轨迹，不表示现场安全认证。

## R02 工艺与设备分工

设备执行旋转工件气力喷丸、停料清扫和余能隔离流程。工艺顺序为：工件夹持锁舱、建立抽风及真实旋转反馈、先建立空气压力、供丸进入质量流量窗口、有效曝光与本周期覆盖完成、关供丸并确认停流、无丸空气清扫、停气停转及余压实测、独立许可解锁、过程记录交接。故障中止普通喷射并保持隔离，不自动解锁。

PLC 负责工艺顺序控制、状态监督及请求/应答握手。专用运动控制器负责主轴旋转同步及内部保护，气力系统负责压力建立及阀门动作。PLC 不直接控制阀门开度或主轴速度，仅发出请求并监督反馈。

## R03 初值、扫描语义与事件历史

新实例从阶段 0 开始，故障码、GoodCount 和 RejectCount 均为 0。公开 HMI 状态码固定为：等待 0、锁舱 10、建立抽风及旋转 20、建立压力 25、供丸 30、曝光 40、停丸 50、清扫 55、隔离 60、解锁 70、交接 80、完成 90、锁存故障 999。91 为保留拒收码，本任务不得主动进入，RejectCount 保持零。

每次调用最多推进一个正常工序，所有动作和状态输出反映本次调用结束时的阶段。新进入工序的调用不计入该工序后续等待时间；从下一次调用累计 CycleMs。等待、完成和故障没有工序超时。内部变量名称、计时和边沿存储方式不属于公开接口。

工艺过程中需要记录七个关键事件历史，用于后续阶段的互锁和输出判断。这些历史在新实例或恢复时初始化为“不成立”，并在特定工艺事件发生时置为“成立”：
1. 旋转确认：在建立抽风及旋转阶段，当抽风流量合格且工件实际转速在 5.0 至 15.0 rpm 之间且驱动未停止时，记录旋转已确认。
2. 供丸确认：在供丸阶段，当丸料质量流量进入 1.0 至 3.0 kg/min 窗口时，记录供丸已确认。
3. 曝光完成：在曝光阶段，当累计等待时间达到 30000 ms 且旋转程序完成信号有效时，记录曝光已完成。
4. 停丸确认：在停丸阶段，当供丸阀关闭且丸料质量流量降至 0.01 kg/min 以下时，记录停丸已确认。
5. 清扫完成：在清扫阶段，当累计等待时间达到 5000 ms 时，记录清扫已完成。
6. 隔离确认：在隔离阶段，当供丸阀关闭、丸料流量低于 0.01 kg/min、空气阀关闭、压力低于 0.05 MPa、驱动停止且转速低于 0.1 rpm 时，记录隔离已确认。
7. 释放确认：在解锁阶段，当舱门打开且未锁定时，记录释放已确认。

故障恢复时，先恢复这些记录的初值（不成立），再应用恢复逻辑的覆盖更新。保持同一阶段时，即使接受了更新历史但不改变阶段的事件，也不能重新计时。改变阶段则重新从 0 开始累计等待时间。

## R04 新周期启动

只在阶段 0 接受新的 StartCmd 上升沿，同时要求 AutoMode、WorkpiecePresent、FixtureLocated、MediaQualified、RecipeQualified、HoseHealthy、ExtractionReady、DoorOpen 成立，DoorLocked 和 RotationProgramDone 不成立，MediaValveClosed 成立，MediaKgMin 小于或等于 0.01，AirValveClosed 成立，PressureMPa 小于或等于 0.05，DriveStopped 成立，RotationRPM 小于或等于 0.1。全局故障仍优先。未满足条件的启动不排队，持续按住不重复触发；在故障或恢复中按住的启动也必须释放后再按才能开始。接受启动时，所有事件历史重置为“不成立”。

## R05 锁舱与建立抽风旋转

接受周期后进入锁舱阶段（10）。收到 DoorClosed、DoorLocked 且 DoorOpen 不成立时，进入建立抽风及旋转阶段（20）。锁舱阶段允许等待 60000 ms，超时故障码 110。

在建立抽风及旋转阶段（20），当 ExtractionFlowOK 成立、RotationRPM 在 5.0 至 15.0 之间且 DriveStopped 不成立时，记录旋转已确认，并进入建立压力阶段（25）。该阶段允许等待 60000 ms，超时故障码 120。

## R06 建立压力与供丸

在建立压力阶段（25），当 PressureMPa 在 0.4 至 0.6 之间时，进入供丸阶段（30）。该阶段允许等待 60000 ms，超时故障码 125。

在供丸阶段（30），当 MediaKgMin 在 1.0 至 3.0 之间时，记录供丸已确认，并进入曝光阶段（40）。该阶段允许等待 60000 ms，超时故障码 130。

## R07 曝光与停丸

在曝光阶段（40），当累计等待时间达到 30000 ms 且 RotationProgramDone 成立时，记录曝光已完成，并进入停丸阶段（50）。该阶段允许等待 60000 ms，超时故障码 140。

在停丸阶段（50），当 MediaValveClosed 成立且 MediaKgMin 小于或等于 0.01 时，记录停丸已确认，并进入清扫阶段（55）。该阶段允许等待 60000 ms，超时故障码 150。

## R08 清扫与隔离

在清扫阶段（55），当累计等待时间达到 5000 ms 时，记录清扫已完成，并进入隔离阶段（60）。该阶段允许等待 60000 ms，超时故障码 155。

在隔离阶段（60），当 MediaValveClosed 成立、MediaKgMin 小于或等于 0.01、AirValveClosed 成立、PressureMPa 小于或等于 0.05、DriveStopped 成立且 RotationRPM 小于或等于 0.1 时，记录隔离已确认，并进入解锁阶段（70）。该阶段允许等待 60000 ms，超时故障码 160。

## R09 解锁与交接

在解锁阶段（70），当 DoorOpen 成立且 DoorLocked 不成立时，记录释放已确认，并进入交接阶段（80）。该阶段允许等待 60000 ms，超时故障码 170。

在交接阶段（80），当 WorkpiecePresent 不成立时，进入完成阶段（90）。该阶段允许等待 60000 ms，超时故障码 180。

完成阶段（90）需 CycleAck 且 WorkpiecePresent 不成立才回等待阶段（0）。GoodCount 只在进入完成阶段时增加一次，持续完成不得重复增加。计数不因确认或故障复位清零。

## R10 工艺指令与输出

LockCmd 在阶段 10、20、25、30、40、50、55、60 为真，其他情况为假。

ExtractCmd 在阶段 20、25、30、40、50、55、60、70、80、999 为真，其他情况为假。

RotateCmd 仅在阶段 20、25、30、40、50、55 且 DoorClosed、DoorLocked 成立、DoorOpen 不成立时为真，其他情况为假。

AirCmd 仅在阶段 25、30、40、50、55 且 ExtractionFlowOK、DoorClosed、DoorLocked 成立、DoorOpen 不成立、RotationRPM 在 5.0 至 15.0 之间且 DriveStopped 不成立时为真，其他情况为假。

MediaCmd 仅在阶段 30、40 且旋转已确认、MediaQualified、RecipeQualified、HoseHealthy、ExtractionFlowOK、DoorClosed、DoorLocked 成立、DoorOpen 不成立、PressureMPa 在 0.4 至 0.6 之间、RotationRPM 在 5.0 至 15.0 之间且 DriveStopped 不成立时为真，其他情况为假。

CoverageEnable 仅在阶段 40 且供丸已确认、DoorClosed、DoorLocked 成立、DoorOpen 不成立、PressureMPa 在 0.4 至 0.6 之间、RotationRPM 在 5.0 至 15.0 之间、DriveStopped 不成立、MediaKgMin 在 1.0 至 3.0 之间时为真，其他情况为假。

UnlockCmd 仅在阶段 70 且曝光已完成、停丸已确认、清扫已完成、隔离已确认、IndependentUnlockPermit 成立、MediaValveClosed 成立、MediaKgMin 小于或等于 0.01、AirValveClosed 成立、PressureMPa 小于或等于 0.05、DriveStopped 成立且 RotationRPM 小于或等于 0.1 时为真，其他情况为假。

ContainmentHold 和 AbortRequest 仅在锁存故障（999）时为真，其他情况为假。

ProcessRecordReady 仅在完成阶段（90）时为真，其他情况为假。

Quarantine 仅在锁存故障（999）且供丸已确认时为真，其他情况为假。

## R11 全局诊断顺序

若调用开始时还未处于锁存故障，按调用开始时的阶段和当前采样输入依次检查，第一项成立即锁存，当前扫描不再正常推进：

1. SafetyOK 为假：1。
2. 周期工序执行中 StopCmd 为真：2；等待或完成不触发此项。
3. 周期工序执行中 AutoMode 为假：3；等待或完成不触发此项。
4. CycleMs 不在 1–100 ms（含边界）：4。
5. PressureMPa 为 NaN 或正负无穷：900。
6. MediaKgMin 为 NaN 或正负无穷：901。
7. RotationRPM 为 NaN 或正负无穷：902。
8. PressureMPa 小于 0.0 或大于 0.8：5。
9. MediaKgMin 小于 0.0 或大于 5.0：6。
10. RotationRPM 小于 0.0 或大于 20.0：7。
11. DoorOpen 与 DoorClosed 同时为真：8。
12. 阶段 10、20、25、30、40、50、55、60 期间 WorkpiecePresent 或 FixtureLocated 为假：9。
13. 阶段 20、25、30、40、50、55、60 期间 DoorClosed、DoorLocked 不成立或 DoorOpen 成立：10。
14. 阶段 20、25、30、40、50、55 期间 MediaQualified、RecipeQualified、HoseHealthy、ExtractionReady 任一为假：11。
15. 阶段 25、30、40、50、55 期间 ExtractionFlowOK 为假，或 RotationRPM 不在 5.0 至 15.0 之间或 DriveStopped 成立：12。
16. 阶段 30、40、50、55 期间 PressureMPa 不在 0.4 至 0.6 之间：13。
17. 阶段 40 期间 MediaKgMin 不在 1.0 至 3.0 之间：14。
18. 阶段 10、20、25 期间 MediaValveClosed 不成立或 MediaKgMin 大于 0.01：15。
19. 阶段 10、20、25、30 期间 RotationProgramDone 为真：16。
20. 阶段 55、60、70、80、90 期间 MediaValveClosed 不成立或 MediaKgMin 大于 0.01：17。
21. 阶段 70、80、90 期间 MediaValveClosed 不成立、MediaKgMin 大于 0.01、AirValveClosed 不成立、PressureMPa 大于 0.05、DriveStopped 不成立或 RotationRPM 大于 0.1：18。

## R12 故障保持与外部恢复

只在调用开始已经处于锁存故障时接受人工复位。ResetCmd 必须成立，并且以下条件必须全部按所列逻辑满足：（（SafetyOK成立，并且RecoveredEmpty成立，并且WorkpiecePresent不成立，并且DoorOpen成立，并且DoorLocked不成立，并且HoseHealthy成立，并且MediaValveClosed成立，并且MediaKgMin不大于0.01，并且AirValveClosed成立，并且PressureMPa不大于0.05，并且DriveStopped成立，并且RotationRPM不大于0.1），并且PressureMPa为有限 binary32 数，并且MediaKgMin为有限 binary32 数，并且RotationRPM为有限 binary32 数）。满足时清除故障码，返回 工件定位与合格丸料/配方检查，清除上次覆盖完成握手（HMI 0）。不额外增加其他输入条件；条件不满足则保持原故障。

有效复位将本周期的事件历史恢复为尚未发生，本批计量值和进度记录恢复为零；累计 GoodCount、RejectCount 保留。本次恢复调用不再处理正常工序或新启动，启动沿仍被观察并消耗。后续非故障调用重新按全局诊断规则检查，非法周期或测量输入不因前次成功恢复而永久豁免。

## R13 状态、数值和互锁约定

Busy 只表示上述周期工序（阶段 10 至 80）；CycleDone 只在完成（90）；Fault 只在锁存故障（999）；FaultCode 在无故障时为零。StateCode、计数及全部输出每次完整更新。

REAL 使用 IEEE 754 binary32，按最近值、偶数舍入；包含 NaN、正负无穷、正负零及次正规数，不用 LREAL 或快速浮点替代。DINT 按有符号 32 位模运算。锁舱与解锁不得同时请求；供丸必须有旋转确认和压力合格；清扫必须有停丸确认；隔离必须有清扫确认；解锁必须有隔离确认和独立许可。

## R98 扫描与边界的共同约定

新实例从等待阶段开始，故障码、累计计数和本批数值记录为零，本周期事件历史均为尚未发生。每个调用只使用一次采样输入。开始时已故障则只处理所列恢复条件；否则先按故障列表的先后顺序锁存第一个全局诊断，命中时不再正常推进。未发生全局故障才处理正常工艺，正常完成反馈或已规定的质量判定优先于同阶段等待超时；一调用最多接受一个工艺阶段规则。

各项时限在累计等待达到或超过门槛时成立，恰好相等也属于到期；不能把“超过”理解为必须再多等一个扫描。进入阶段的扫描不计入新阶段等待，从下一调用开始累加 CycleMs；没有阶段变化的事件确认不清等待时间。各阶段不得串用计时。所有输出在调用末尾按已接受事件和同一采样输入完整更新。

每个扫描都观察启动沿，包括故障和恢复扫描。未被接受的启动不排队，保持按下不能在恢复后自行开始。新故障不能在同一扫描被复位；完成交接和新启动也不能合并为同一调用。累计合格/拒收计数仅在相应完成阶段被新进入时加一，交接及人工复位不清零。REAL 阈值按 binary32 最近偶数舍入解释，DINT 运算遵循有符号32位模语义。
