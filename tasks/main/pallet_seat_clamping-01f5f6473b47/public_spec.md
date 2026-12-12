## R01 交付与接口

编写 IEC 61131-3 ST 功能块 DUT。仅提交完整 ST，注释使用 (* ... *)，不包含 PROGRAM、CONFIGURATION、内联 C 或厂商专有语法。内部变量、辅助块、阶段表示和存储布局自由，标识符不得与 IEC 类型、内置函数产生大小写不敏感重名。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、AirOK、MachineStopped、TransferAbove、TransferAtSeat、TransferClear、ArmGripping、ModuleLocked、ModuleUnlocked、PalletOnModule、RobotAlarm。DINT 输入 CycleMs，单位 ms。REAL 输入 SeatGapMm（mm）、OpenPressureBar（bar）、LockPressureBar（bar）。

BOOL 输出：Busy、CycleDone、Fault、UnlockCmd、CleanAirCmd、LowerPalletCmd、ReleasePalletCmd、RetractRobotCmd、MachiningPermit。DINT 输出：StateCode、FaultCode、GoodCount、RejectCount。

本任务源自已有工程仿真规范，非独立采集的现场需求。SafetyOK 来自独立保护系统；监督动作请求不等于执行器真实动作反馈。机械保持、独立联锁、驱动内部闭环及化学/热力过程的实体安全由外部系统承担。本任务只评价规定的接口轨迹，不表示现场安全认证。

## R02 设备分工与工艺流程

工艺顺序为：气动解锁 → 定位面吹扫 → 机械手落座 → 间隙确认 → 弹簧夹紧及气压监测 → 松手交接 → 机械手退出 → 加工许可。

UnlockCmd 是解锁请求，ModuleUnlocked 表示模块已解锁；CleanAirCmd 是吹扫请求；LowerPalletCmd 是落座请求；ReleasePalletCmd 是松手请求；RetractRobotCmd 是退出请求；MachiningPermit 是加工许可。TransferAbove 表示机械手在空夹具上方，TransferAtSeat 表示机械手在落座位置，TransferClear 表示机械手已退出加工区。ArmGripping 表示机械手正在夹持托盘。ModuleLocked 表示弹簧夹紧已锁定，ModuleUnlocked 表示弹簧夹紧已解锁。PalletOnModule 表示托盘在模块上。SeatGapMm 表示托盘与定位面的间隙。OpenPressureBar 表示解锁气压，LockPressureBar 表示锁紧气压。

## R03 初值与扫描语义

新实例从阶段 0 开始，故障码、GoodCount、RejectCount 为零。公开 HMI 码固定为：等待 0、解锁 10、吹扫 20、落座 30、间隙确认 40、夹紧确认 50、松手 60、退出 70、完成 90、锁存故障 999。91 为保留拒收码，本任务不得主动进入，RejectCount 保持零。

每次调用最多推进一个正常工序，所有动作和状态输出反映本次调用结束时的阶段。新进入工序的调用不计入该工序后续等待时间；从下一次调用累计 CycleMs。等待、完成和故障没有工序超时。内部变量名称、计时和边沿存储方式不属于公开接口。

## R04 新周期启动

只在阶段 0 接受新的 StartCmd 上升沿，同时要求 AutoMode、WorkpiecePresent、MachineStopped、TransferAbove、ArmGripping 成立，PalletOnModule 不成立。全局故障仍优先。未满足条件的启动不排队，持续按住不重复触发；在故障或恢复中按住的启动也必须释放后再按才能开始。

## R05 工序过程与历史

接受周期后进入解锁阶段；本周期的吹扫、落座、夹紧三个完成事件重新记为尚未发生。解锁阶段收到 ModuleUnlocked 且 OpenPressureBar ≥ 1.5 bar 才进入吹扫阶段。吹扫阶段累计等待 300 ms 后进入落座阶段，并记住“已吹扫”状态。落座阶段收到 TransferAtSeat 且 PalletOnModule 才进入间隙确认阶段。间隙确认阶段累计等待 200 ms 且 SeatGapMm ≤ 0.05 mm 才进入夹紧确认阶段，并记住“已落座”状态。夹紧确认阶段收到 ModuleLocked 且 LockPressureBar ≥ 1.5 bar 才进入松手阶段，并记住“已夹紧”状态。松手阶段收到 ArmGripping 为假才进入退出阶段。退出阶段收到 TransferClear 才进入完成阶段。完成阶段收到 CycleAck 才回等待。GoodCount 只在进入完成阶段时增加一次，持续完成不得重复增加。计数不因确认或故障复位清零。

## R06 工序时限

解锁、吹扫、落座、间隙确认、夹紧确认、松手、退出各允许等待 3000 ms，超时代码依次为 110、120、130、140、150、160、170。累计到达或超过时限且没有该阶段正常完成反馈时锁存超时；正常反馈恰在时限调用到达时先接受反馈。不同工序不串算时间，全局故障先于正常反馈和超时。

## R07 工艺指令与输出

UnlockCmd 仅在解锁、吹扫、落座、间隙确认阶段且 MachineStopped、ArmGripping 为真时请求。

CleanAirCmd 仅在吹扫阶段且 TransferAbove为真、PalletOnModule为假、ModuleUnlocked 为真时请求。

LowerPalletCmd 仅在落座阶段且 ModuleUnlocked、OpenPressureBar ≥ 1.5 bar、ArmGripping、MachineStopped 为真时请求。

ReleasePalletCmd 仅在松手阶段且 ModuleLocked、LockPressureBar ≥ 1.5 bar、SeatGapMm ≤ 0.05 mm、PalletOnModule、MachineStopped 为真时请求。

RetractRobotCmd 仅在退出阶段且 ArmGripping 为假、ModuleLocked、PalletOnModule、MachineStopped 为真时请求。

MachiningPermit 仅在完成阶段且 ModuleLocked为真、ModuleUnlocked为假、LockPressureBar ≥ 1.5 bar、SeatGapMm ≤ 0.05 mm、PalletOnModule、TransferClear、ArmGripping 为假时请求。

未要求的 BOOL 动作每次都写 FALSE，不能保留旧命令。

## R08 全局诊断顺序

若调用开始时还未处于锁存故障，按调用开始时的阶段和当前采样输入依次检查，第一项成立即锁存，当前扫描不再正常推进：

1. SafetyOK 为假：1。
2. 周期工序执行中 StopCmd 为真：2；等待或完成不触发此项。
3. 周期工序执行中 AutoMode 为假：3；等待或完成不触发此项。
4. CycleMs 不在 1–100 ms（含边界）：4。
5. SeatGapMm 为 NaN 或正负无穷：900。
6. OpenPressureBar 为 NaN 或正负无穷：901。
7. LockPressureBar 为 NaN 或正负无穷：902。
8. AirOK 为假：5。
9. RobotAlarm 为真：6。
10. ModuleLocked 与 ModuleUnlocked 同时为真，或 TransferAbove 与 TransferAtSeat 同时为真，或 TransferClear 与 TransferAtSeat 同时为真：10。
11. SeatGapMm < 0.0 或 > 2.0，或 OpenPressureBar < 0.0 或 > 3.0，或 LockPressureBar < 0.0 或 > 3.0：11。
12. 周期工序执行中 MachineStopped 为假：12；等待或完成不触发此项。
13. 解锁、吹扫、落座、间隙确认、夹紧确认阶段 ArmGripping 为假：13。
14. 解锁、吹扫阶段 TransferAbove 为假：14。
15. 吹扫阶段 PalletOnModule 为真：15。
16. 吹扫、落座、间隙确认阶段 ModuleUnlocked 为假或 OpenPressureBar < 1.5 bar：16。
17. 间隙确认、夹紧确认、松手阶段 TransferAtSeat 为假：17。
18. 间隙确认、夹紧确认、松手、退出、完成阶段 PalletOnModule 为假：18。
19. 夹紧确认、松手、退出、完成阶段 SeatGapMm > 0.05 mm：19。
20. 松手、退出、完成阶段 ModuleLocked 为假或 LockPressureBar < 1.5 bar：20。
21. 退出、完成阶段 ArmGripping 为真：21。
22. 完成阶段 TransferClear 为假：22。

## R09 故障保持

保持首个 FaultCode，后续诊断不覆盖。故障中 UnlockCmd、CleanAirCmd、LowerPalletCmd、ReleasePalletCmd、RetractRobotCmd、MachiningPermit 均为假，不继续正常的落座、松手或退出工序。发生新故障的同一次调用，即使 ResetCmd 同时为真也不能立刻清除该故障。

## R10 外部恢复

只在调用开始已经处于锁存故障时接受人工复位。ResetCmd 必须成立，并且以下条件必须全部按所列逻辑满足：（（SafetyOK成立，并且AirOK成立，并且RobotAlarm不成立，并且MachineStopped成立，并且TransferAbove成立，并且TransferAtSeat不成立，并且ArmGripping成立，并且PalletOnModule不成立），并且SeatGapMm为有限 binary32 数，并且OpenPressureBar为有限 binary32 数，并且LockPressureBar为有限 binary32 数）。满足时清除故障码，返回 机械手持托盘在空夹具上方（HMI 0）。不额外增加其他输入条件；条件不满足则保持原故障。

有效复位将本周期的事件历史恢复为尚未发生，本批计量值和进度记录恢复为零；累计 GoodCount、RejectCount 保留。本次恢复调用不再处理正常工序或新启动，启动沿仍被观察并消耗。后续非故障调用重新按全局诊断规则检查，非法周期或测量输入不因前次成功恢复而永久豁免。

## R11 状态、数值和互锁约定

Busy 只表示上述七个周期工序；CycleDone 只在完成；Fault 只在锁存故障；FaultCode 在无故障时为零。StateCode、计数及全部输出每次完整更新。

REAL 使用 IEEE 754 binary32，按最近值、偶数舍入；包含 NaN、正负无穷、正负零及次正规数，不用 LREAL 或快速浮点替代。DINT 按有符号 32 位模运算。解锁与锁紧不得同时请求；落座必须有解锁和气压；松手必须有夹紧和气压；退出必须有托盘在位且机械手已松手。

## R98 扫描与边界的共同约定

新实例从等待阶段开始，故障码、累计计数和本批数值记录为零，本周期事件历史均为尚未发生。每个调用只使用一次采样输入。开始时已故障则只处理所列恢复条件；否则先按故障列表的先后顺序锁存第一个全局诊断，命中时不再正常推进。未发生全局故障才处理正常工艺，正常完成反馈或已规定的质量判定优先于同阶段等待超时；一调用最多接受一个工艺阶段规则。

各项时限在累计等待达到或超过门槛时成立，恰好相等也属于到期；不能把“超过”理解为必须再多等一个扫描。进入阶段的扫描不计入新阶段等待，从下一调用开始累加 CycleMs；没有阶段变化的事件确认不清等待时间。各阶段不得串用计时。所有输出在调用末尾按已接受事件和同一采样输入完整更新。

每个扫描都观察启动沿，包括故障和恢复扫描。未被接受的启动不排队，保持按下不能在恢复后自行开始。新故障不能在同一扫描被复位；完成交接和新启动也不能合并为同一调用。累计合格/拒收计数仅在相应完成阶段被新进入时加一，交接及人工复位不清零。REAL 阈值按 binary32 最近偶数舍入解释，DINT 运算遵循有符号32位模语义。
