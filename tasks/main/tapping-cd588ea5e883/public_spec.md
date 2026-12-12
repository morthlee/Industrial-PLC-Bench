# 刚性攻丝单元：公开工艺需求

## R01 交付与接口

为预钻孔工件攻丝单元编写 IEC 61131-3 ST 功能块 DUT，辅助 FB 在 DUT 前声明。只提交完整 ST，注释使用 (* ... *)，不包含 PROGRAM、CONFIGURATION、内联 C、厂家专有语法。内部存储和控制结构可自行选择，标识符不得与 IEC 类型、内置函数产生大小写不敏感重名。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、AirOK、ClampClosed、ClampOpen、TapReady、TapBusy、TapDone、ToolHome、TapAlarm。DINT 输入 CycleMs，单位 ms。REAL 输入 TorqueNm，单位 N·m。

DINT 输出：StateCode、FaultCode、GoodCount、RejectCount。BOOL 输出：Busy、CycleDone、Fault、ClampCloseCmd、ClampOpenCmd、TapExecute、TapAbort。REAL 输出：PitchMmCmd、SpeedRpmCmd、FeedMmMinCmd。

## R02 设备分工

专用运动控制器负责主轴与进给同步、攻入、反转退丝和内部保护，PLC 只做夹具监督及请求/应答握手，不用普通正反转线圈模拟刚性攻丝。TapExecute 是等待接收期间保持的请求电平，TapBusy 表示控制器接收并执行，TapDone 表示加工完成，ToolHome 表示刀具回到安全位置。夹具失电时机械保持，松夹需要独立命令；SafetyOK 来自独立保护系统，本任务不实现安全控制器。

## R03 初值与扫描语义

新实例从等待开始，故障码和计数为零。公开 HMI 码固定为：等待 0、夹紧 10、请求攻丝并等待接收 20、等待加工完成 30、确认刀具回安全位 40、松夹 50、完成 90、锁存故障 999。91 为保留拒收码，本任务不得主动进入，RejectCount 保持零。

每次调用最多推进一个正常工序，所有动作和状态输出反映本次调用结束时的阶段。新进入工序的调用不计入该工序后续等待时间；从下一次调用累计 CycleMs。等待、完成和故障没有工序超时。内部变量名称、计时和边沿存储方式不属于公开接口。

## R04 新周期启动

只在等待阶段接受新的 StartCmd 上升沿，同时要求 AutoMode、WorkpiecePresent、ClampOpen、ToolHome、TapReady 成立，TapBusy、TapDone、TapAlarm 均不成立。全局故障仍优先。未满足条件的启动不排队，持续按住不重复触发；在故障或恢复中按住的启动也必须释放后再按才能开始。

## R05 夹紧和加工握手

接受周期后夹紧，收到 ClampClosed 才进入请求阶段。请求保持至 TapBusy 确认，随后撤销 TapExecute 并等待加工完成。完成必须同时满足 TapDone 和非 TapBusy；之后单独等待 ToolHome，再进入松夹。不能在一次调用中跨过这些阶段。请求阶段 TapBusy 和 TapDone 同时为真时允许接收 Busy；尚未收到 Busy 却只有 Done 的情况按 R09 诊断。

## R06 松夹和完成

松夹请求仅在松夹阶段且 ToolHome 为真、TapBusy 为假时发出。松夹阶段收到 ClampOpen 确认后报告完成，GoodCount 只在进入完成时增加一次，持续完成不得重复增加。完成需 CycleAck 且 WorkpiecePresent 为假才回等待；确认调用不同时接受新周期。计数不因确认或故障复位清零。

## R07 工艺指令与输出

PitchMmCmd 始终为 1.0 mm，包括等待、完成和故障。SpeedRpmCmd、FeedMmMinCmd 在请求、等待加工完成、确认刀具回位三个阶段分别为 300.0 rpm 和 300.0 mm/min，其余阶段为 0.0。

ClampCloseCmd 只在夹紧、请求、加工等待、刀具回位确认阶段为真；ClampOpenCmd 遵循 R06。TapExecute 只在等待 Busy 的请求阶段为真；TapAbort 只在锁存故障时为真。未要求的 BOOL 动作每次都写 FALSE，不能保留旧命令。

## R08 工序时限

夹紧、等待 Busy、等待加工 Done、等待刀具回安全位、松夹各允许等待 3000 ms，超时代码依次为 110、120、130、140、150。累计到达或超过时限且没有该阶段正常完成反馈时锁存超时；正常反馈恰在时限调用到达时先接受反馈。不同工序不串算时间，全局故障先于正常反馈和超时。

## R09 全局诊断顺序

若调用开始时还未处于锁存故障，按调用开始时的阶段和当前采样输入依次检查，第一项成立即锁存，当前扫描不再正常推进：

1. SafetyOK 为假：1。
2. 周期工序执行中 StopCmd 为真：2；等待或完成不触发此项。
3. 周期工序执行中 AutoMode 为假：3；等待或完成不触发此项。
4. CycleMs 不在 1–100 ms（含边界）：4。
5. TorqueNm 为 NaN 或正负无穷：900。
6. AirOK 为假：5。
7. ClampClosed 与 ClampOpen 同时为真：6。
8. TapAlarm 为真：20。
9. 请求、加工等待、刀具回位确认期间 ClampClosed 为假：21。
10. 夹紧、请求、加工等待、刀具回位确认期间 WorkpiecePresent 为假：22。
11. 请求、加工等待、刀具回位确认期间 TorqueNm 大于 8.0：23；等于 8.0 不超限。
12. 请求阶段 TapDone 为真但 TapBusy 为假：24，表示未接收请求便出现旧完成信号。
13. 加工等待阶段 TapBusy、TapDone 均为假：25，表示过程无完成确认却消失。

## R10 故障保持

保持首个 FaultCode，后续诊断不覆盖。故障中 TapAbort 为真，夹紧、松夹和加工请求输出为假，速度及进给指令为零；不由 PLC 发起自动退丝、松夹或重新加工。发生新故障的同一次调用，即使 ResetCmd 同时为真也不能立刻清除该故障。

## R11 外部恢复

调用开始已处于故障时，只有 ResetCmd、SafetyOK、AirOK、ToolHome、ClampOpen 成立，TapBusy、TapAlarm、ClampClosed 均为假，且 TorqueNm 为有限 binary32 数，才清故障并回等待，计数保留。恢复不额外依赖 AutoMode、StartCmd、CycleAck、WorkpiecePresent、TapReady、TapDone 或 CycleMs，也不以扭矩超过加工阈值为由拒绝有限值恢复；正常诊断在后续正常调用重新生效。复位调用只恢复，不启动加工。

## R12 状态、数值和互锁约定

Busy 只表示上述五个周期工序；CycleDone 只在完成；Fault 只在锁存故障；FaultCode 在无故障时为零。StateCode、计数及全部输出每次完整更新。

REAL 使用 IEEE 754 binary32，按最近值、偶数舍入；包含 NaN、正负无穷、正负零及次正规数，不用 LREAL 或快速浮点替代。DINT 按有符号 32 位模运算。夹紧与松夹不得同时请求；TapExecute 必须有夹紧和工件在位；松夹必须有刀具回位且加工非 Busy。
