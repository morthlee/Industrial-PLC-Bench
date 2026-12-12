## R01 交付与接口

编写 IEC 61131-3 ST 功能块 DUT。仅提交完整 ST，注释使用 (* ... *)，不包含 PROGRAM、CONFIGURATION、内联 C 或厂商专有语法。内部变量、辅助块、阶段表示和存储布局自由，标识符不得与 IEC 类型、内置函数产生大小写不敏感重名。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、AirOK、ClampClosed、ClampOpen、RollerClear、AxialHome、AxisStopped、SpindleStopped、DriveReady、DriveFault、ToolQualified、SurfacePrepared、ForceValid、LubeReady、LubeFlow。DINT 输入 CycleMs，单位 ms。REAL 输入 RollingForceN（单位 N）、AxialPositionMm（单位 mm）、SpindleRpm（单位 rpm）。

BOOL 输出：Busy、CycleDone、Fault、ClampCloseCmd、ClampOpenCmd、LubeCmd、SpindleRun、RollerLoad、RollerRetract、AxialFeed、AxialReturn、MotionAbort、QualityOK。DINT 输出：StateCode、FaultCode、GoodCount、RejectCount。REAL 输出：ForceSetpointN、SpeedSetpointRpm、EndPositionMm。

SafetyOK 来自外部独立保护系统；监督动作请求不等于执行器真实动作反馈。机械保持、独立联锁、驱动内部闭环及化学/热力过程的实体安全由外部系统承担。本任务只评价规定的接口轨迹，不表示现场安全认证。

## R02 设备分工与工艺背景

本单元执行预车轴颈外圆单滚轮滚压光整工艺。流程为：预车轴颈夹紧 → 润滑和主轴准备 → 弹簧滚轮径向加载并检测力 → 轴向连续滚压 → 终点停轴向进给 → 卸力并径向脱离 → 无接触轴向返回 → 停主轴和润滑 → 松夹。失力、过载、失速或位置异常停机且不自动补滚。

PLC 负责工艺顺序控制、状态监督及请求/应答握手。运动控制器负责主轴同步、轴向进给/返回、滚轮径向动作及内部保护。RollerLoad 是等待接收期间保持的请求电平，RollerClear 表示滚轮已径向脱离，AxialHome 表示轴向回到安全位置，AxisStopped 表示轴向运动停止，SpindleStopped 表示主轴停止，LubeFlow 表示润滑液流动。

## R03 初值与扫描语义

新实例从等待阶段（StateCode 0）开始，故障码和计数为零。公开 HMI 码固定为：等待 0、夹紧 10、建立润滑 15、主轴加速 20、径向加载 25、轴向滚压 30、卸力脱离 35、轴向返回 40、停主轴 50、停润滑 60、松夹 80、完成 90、锁存故障 999。91 为保留拒收码，本任务不得主动进入，RejectCount 保持零。

每次调用最多推进一个正常工序，所有动作和状态输出反映本次调用结束时的阶段。新进入工序的调用不计入该工序后续等待时间；从下一次调用累计 CycleMs。等待、完成和故障没有工序超时。内部变量名称、计时和边沿存储方式不属于公开接口。

每扫描观察 StartCmd，包括故障及恢复扫描；仅由本扫描为真、上一扫描为假识别新启动沿。未接受的启动沿不排队。条件及同时更新的事件记录均取更新前的值；输出按本扫描处理后的阶段、记录、故障与同一输入计算。

## R04 工艺事件历史

工艺过程中需要记录四个关键事件，用于确保工艺完整性：
1. 力建立确认：在径向加载阶段确认滚轮接触工件并建立规定滚压力时置位。
2. 滚压终点确认：在轴向滚压阶段到达终点并停止轴向运动时置位。
3. 力解除确认：在卸力脱离阶段确认滚轮径向脱离且力降至安全值时置位。
4. 返回完成确认：在轴向返回阶段确认轴向回到原点并停止时置位。

新实例或故障恢复时，这四个事件记录均重置为不成立。在正常工艺推进中，上述事件在对应阶段成功完成时置位，并在后续阶段保持，直到周期结束或故障恢复。

## R05 新周期启动

只在等待阶段（StateCode 0）接受新的 StartCmd 上升沿，同时要求 AutoMode、WorkpiecePresent、ClampOpen、ToolQualified、SurfacePrepared、RollerClear、ForceValid、RollingForceN ≤ 50.0、AxialHome、AxisStopped、AxialPositionMm ≤ 0.05、SpindleStopped、SpindleRpm ≤ 1.0、LubeFlow 为假成立。全局故障仍优先。未满足条件的启动不排队，持续按住不重复触发；在故障或恢复中按住的启动也必须释放后再按才能开始。接受启动时，四个工艺事件记录均重置为不成立。

## R06 夹紧与润滑准备

接受周期后进入夹紧阶段（StateCode 10），发出 ClampCloseCmd。收到 ClampClosed 确认后进入建立润滑阶段（StateCode 15），发出 LubeCmd。收到 LubeFlow 确认后进入主轴加速阶段（StateCode 20）。

## R07 主轴加速与径向加载

主轴加速阶段（StateCode 20）发出 SpindleRun 请求。当 SpindleStopped 为假且 SpindleRpm 在 450.0 至 550.0 rpm 之间时，进入径向加载阶段（StateCode 25）。

径向加载阶段（StateCode 25）发出 RollerLoad 请求。当 RollerClear 为假（表示滚轮已接触）、ForceValid 为真、RollingForceN 在 900.0 至 1100.0 N 之间时，确认力建立，置位力建立确认事件，进入轴向滚压阶段（StateCode 30）。

## R08 轴向滚压与终点

轴向滚压阶段（StateCode 30）发出 AxialFeed 请求，同时保持 RollerLoad、LubeCmd、SpindleRun。当 AxialPositionMm ≥ 20.0 且 AxisStopped 为真时，确认滚压完成，置位滚压终点确认事件，进入卸力脱离阶段（StateCode 35）。

## R09 卸力、脱离与返回

卸力脱离阶段（StateCode 35）发出 RollerRetract 请求，撤销 RollerLoad。当 RollerClear 为真、ForceValid 为真、RollingForceN ≤ 50.0 N 时，确认力解除，置位力解除确认事件，进入轴向返回阶段（StateCode 40）。

轴向返回阶段（StateCode 40）发出 AxialReturn 请求，同时保持 RollerRetract、LubeCmd、SpindleRun。当 AxialHome 为真、AxisStopped 为真、AxialPositionMm ≤ 0.05 mm 时，确认返回完成，置位返回完成确认事件，进入停主轴阶段（StateCode 50）。

## R10 停主轴、停润滑与松夹

停主轴阶段（StateCode 50）撤销 SpindleRun 请求。当 SpindleStopped 为真且 SpindleRpm ≤ 1.0 rpm 时，进入停润滑阶段（StateCode 60）。

停润滑阶段（StateCode 60）撤销 LubeCmd 请求。当 LubeFlow 为假时，进入松夹阶段（StateCode 80）。

松夹阶段（StateCode 80）发出 ClampOpenCmd 请求，同时保持 RollerRetract。当 ClampOpen 为真、RollerClear 为真、ForceValid 为真、RollingForceN ≤ 50.0 N、AxialHome 为真、AxisStopped 为真、AxialPositionMm ≤ 0.05 mm、SpindleStopped 为真、SpindleRpm ≤ 1.0 rpm、LubeFlow 为假时，进入完成阶段（StateCode 90）。

## R11 完成与交接

完成阶段（StateCode 90）报告 CycleDone，GoodCount 只在进入完成时增加一次，持续完成不得重复增加。完成需 CycleAck 且 WorkpiecePresent 为假才回等待；确认调用不同时接受新周期。计数不因确认或故障复位清零。

## R12 工艺指令与输出

ForceSetpointN 始终为 1000.0 N，包括等待、完成和故障。SpeedSetpointRpm 始终为 500.0 rpm。EndPositionMm 始终为 20.0 mm。

ClampCloseCmd 只在夹紧、建立润滑、主轴加速、径向加载、轴向滚压、卸力脱离、轴向返回、停主轴、停润滑阶段为真；ClampOpenCmd 遵循 R10 松夹条件。LubeCmd 在建立润滑、主轴加速、径向加载、轴向滚压、卸力脱离、轴向返回、停主轴阶段为真。SpindleRun 在主轴加速、径向加载、轴向滚压、卸力脱离、轴向返回阶段为真。

RollerLoad 仅在径向加载和轴向滚压阶段，且 ClampClosed、WorkpiecePresent、LubeFlow 为真、SpindleStopped 为假、SpindleRpm 在 450.0 至 550.0 rpm 之间时为真。RollerRetract 在卸力脱离、轴向返回、停主轴、停润滑、松夹、完成阶段为真。

AxialFeed 仅在轴向滚压阶段，且 ClampClosed、WorkpiecePresent、LubeFlow 为真、SpindleStopped 为假、SpindleRpm 在 450.0 至 550.0 rpm 之间、RollerClear 为假、ForceValid 为真、RollingForceN 在 900.0 至 1100.0 N 之间时为真。AxialReturn 仅在轴向返回阶段，且 ClampClosed、WorkpiecePresent、LubeFlow 为真、SpindleStopped 为假、SpindleRpm 在 450.0 至 550.0 rpm 之间、RollerClear 为真、ForceValid 为真、RollingForceN ≤ 50.0 N 时为真。

MotionAbort 只在锁存故障时为真。QualityOK 只在完成阶段为真。未要求的 BOOL 动作每次都写 FALSE，不能保留旧命令。

## R13 工序时限

夹紧、建立润滑、主轴加速、径向加载、轴向滚压、卸力脱离、轴向返回、停主轴、停润滑、松夹各允许等待 4000 ms，超时代码依次为 110、115、120、125、130、135、140、150、160、180。累计到达或超过时限且没有该阶段正常完成反馈时锁存超时；正常反馈恰在时限调用到达时先接受反馈。不同工序不串算时间，全局故障先于正常反馈和超时。

## R14 全局诊断顺序

若调用开始时还未处于锁存故障，按调用开始时的阶段和当前采样输入依次检查，第一项成立即锁存，当前扫描不再正常推进：

1. SafetyOK 为假：1。
2. 周期工序执行中 StopCmd 为真：2；等待或完成不触发此项。
3. 周期工序执行中 AutoMode 为假：3；等待或完成不触发此项。
4. CycleMs 不在 1–100 ms（含边界）：4。
5. RollingForceN 为 NaN 或正负无穷：900。
6. AxialPositionMm 为 NaN 或正负无穷：901。
7. SpindleRpm 为 NaN 或正负无穷：902。
8. AirOK 为假：5。
9. ClampClosed 与 ClampOpen 同时为真：6。
10. DriveReady 为假、DriveFault 为真或 LubeReady 为假：7。
11. 周期工序执行中 WorkpiecePresent 为假：8；等待或完成不触发此项。
12. 周期工序执行中 ClampClosed 为假：9；等待或完成不触发此项。
13. ForceValid 为假：10。
14. 夹紧、建立润滑、主轴加速、径向加载、轴向滚压阶段中 ToolQualified 为假或 SurfacePrepared 为假：11。
15. 主轴加速、径向加载、轴向滚压、卸力脱离、轴向返回、停主轴阶段中 LubeFlow 为假：12。
16. 径向加载、轴向滚压、卸力脱离、轴向返回阶段中 SpindleStopped 为真或 SpindleRpm 不在 450.0 至 550.0 rpm 之间：13。
17. 轴向滚压阶段中 RollerClear 为真、ForceValid 为假或 RollingForceN 不在 900.0 至 1100.0 N 之间：14。
18. 等待、夹紧、建立润滑、主轴加速、轴向返回、停主轴、停润滑、松夹、完成阶段中 RollerClear 为假、ForceValid 为假或 RollingForceN > 50.0 N：15。
19. 等待、夹紧、建立润滑、主轴加速、径向加载、停主轴、停润滑、松夹、完成阶段中 AxialHome 为假、AxisStopped 为假或 AxialPositionMm > 0.05 mm：16。
20. 卸力脱离阶段中 AxialPositionMm < 20.0 mm 或 AxisStopped 为假：17。
21. AxialHome 为真且 AxialPositionMm > 0.05 mm：18。
22. SpindleStopped 为真且 SpindleRpm > 1.0 rpm：19。
23. 等待、夹紧、建立润滑、停润滑、松夹、完成阶段中 SpindleStopped 为假：20。
24. 等待、夹紧、松夹、完成阶段中 LubeFlow 为真：21。
25. RollingForceN < 0.0 N 或 RollingForceN > 1200.0 N：22。
26. AxialPositionMm < 0.0 mm、AxialPositionMm > 20.5 mm 或 SpindleRpm < 0.0 rpm：23。

## R15 故障保持

保持首个 FaultCode，后续诊断不覆盖。故障中 MotionAbort 为真，夹紧、松夹、润滑、主轴、滚轮加载/脱离、轴向进给/返回输出为假，速度及进给指令为零；不由 PLC 发起自动退丝、松夹或重新加工。发生新故障的同一次调用，即使 ResetCmd 同时为真也不能立刻清除该故障。

## R16 外部恢复

只在调用开始已经处于锁存故障时接受人工复位。ResetCmd 必须成立，并且以下条件必须全部按所列逻辑满足：（（SafetyOK成立，并且AirOK成立，并且ClampOpen成立，并且ClampClosed不成立，并且DriveReady成立，并且DriveFault不成立，并且LubeReady成立，并且ToolQualified成立，并且SurfacePrepared成立，并且RollerClear成立，并且ForceValid成立，并且RollingForceN不大于50.0，并且AxialHome成立，并且AxisStopped成立，并且AxialPositionMm不大于0.05，并且SpindleStopped成立，并且SpindleRpm不大于1.0，并且LubeFlow不成立），并且RollingForceN为有限 binary32 数，并且AxialPositionMm为有限 binary32 数，并且SpindleRpm为有限 binary32 数）。满足时清除故障码，返回 核对本件预车表面、滚轮和原位（HMI 0）。不额外增加其他输入条件；条件不满足则保持原故障。

有效复位将本周期的事件历史恢复为尚未发生，本批计量值和进度记录恢复为零；累计 GoodCount、RejectCount 保留。本次恢复调用不再处理正常工序或新启动，启动沿仍被观察并消耗。后续非故障调用重新按全局诊断规则检查，非法周期或测量输入不因前次成功恢复而永久豁免。

## R17 状态、数值和互锁约定

Busy 只表示上述周期工序；CycleDone 只在完成；Fault 只在锁存故障；FaultCode 在无故障时为零。StateCode、计数及全部输出每次完整更新。

REAL 使用 IEEE 754 binary32，按最近值、偶数舍入；包含 NaN、正负无穷、正负零及次正规数，不用 LREAL 或快速浮点替代。DINT 按有符号 32 位模运算。夹紧与松夹不得同时请求；RollerLoad 必须有夹紧、工件在位、润滑流动、主轴运行且转速在窗口内；AxialFeed 必须有夹紧、工件在位、润滑流动、主轴运行且转速在窗口内、滚轮接触且力在窗口内；AxialReturn 必须有夹紧、工件在位、润滑流动、主轴运行且转速在窗口内、滚轮脱离且力低于阈值。

## R98 扫描与边界的共同约定

新实例从等待阶段开始，故障码、累计计数和本批数值记录为零，本周期事件历史均为尚未发生。每个调用只使用一次采样输入。开始时已故障则只处理所列恢复条件；否则先按故障列表的先后顺序锁存第一个全局诊断，命中时不再正常推进。未发生全局故障才处理正常工艺，正常完成反馈或已规定的质量判定优先于同阶段等待超时；一调用最多接受一个工艺阶段规则。

各项时限在累计等待达到或超过门槛时成立，恰好相等也属于到期；不能把“超过”理解为必须再多等一个扫描。进入阶段的扫描不计入新阶段等待，从下一调用开始累加 CycleMs；没有阶段变化的事件确认不清等待时间。各阶段不得串用计时。所有输出在调用末尾按已接受事件和同一采样输入完整更新。

每个扫描都观察启动沿，包括故障和恢复扫描。未被接受的启动不排队，保持按下不能在恢复后自行开始。新故障不能在同一扫描被复位；完成交接和新启动也不能合并为同一调用。累计合格/拒收计数仅在相应完成阶段被新进入时加一，交接及人工复位不清零。REAL 阈值按 binary32 最近偶数舍入解释，DINT 运算遵循有符号32位模语义。
