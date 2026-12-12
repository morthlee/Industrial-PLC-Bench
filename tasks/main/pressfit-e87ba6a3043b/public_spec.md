# 伺服压装力—位移质量判定：公开工艺需求

## R01 交付与接口

编写 IEC 61131-3 ST 功能块 DUT。只提交完整 ST，注释用 (* ... *)；不含 PROGRAM、CONFIGURATION、内联 C、厂家专有语法。内部变量与控制结构自由，避免 IEC 大小写不敏感保留名称冲突。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、AirOK、ClampClosed、ClampOpen、RamTop、DriveReady、DriveAlarm。DINT 输入 CycleMs（ms）。REAL 输入 PositionMm（压入深度 mm）、ForceN（压入力 N）。

DINT 输出：StateCode、FaultCode、GoodCount、RejectCount。BOOL 输出：Busy、CycleDone、Fault、ClampCloseCmd、ClampOpenCmd、ApproachCmd、ForceModeCmd、RetractCmd、QualityOK、QualityNOK。REAL 输出 ForceSetpointN。

## R02 设备与任务

对定位后的轴套或轴承组件进行夹紧、位置接近、伺服力控压入、力—位移窗口保持、回程、松夹和质量分类。伺服驱动执行内环，PLC 不直接实现力控。夹具失电机械保持、松夹需独立请求，SafetyOK 由独立保护系统提供。过力是设备过程故障，深度或保持窗口不合格是本件质量拒收，二者不得混淆。

## R03 初值与扫描规则

新实例等待，计数与故障码为零，本件尚未被判拒收。公开 StateCode：等待 0、夹紧 10、位置接近 20、力控压入 30、窗口保持 40、回程 50、松夹 60、合格完成 90、不合格完成 91、故障 999。

每次只推进一个正常工序，输出用本次调用结束阶段计算。新进入阶段的扫描不计入该阶段等待时间，从下一次调用累加 CycleMs。等待、两种完成和故障不超时。内部状态、计时和质量历史的存储方式自由。

## R04 启动与夹紧

仅在等待阶段、AutoMode、WorkpiecePresent、ClampOpen、RamTop、DriveReady 成立且 DriveAlarm 为假时，新的 StartCmd 上升沿可启动。启动失败不排队，持续按住不重复触发，故障和恢复期间的启动沿也要被消耗。每个新周期清除上一件的拒收历史。接受后夹紧，ClampClosed 确认才进入位置接近。

## R05 接近与压入

位置接近阶段达到 PositionMm ≥ 2.0 时转入力控压入。力控压入中，PositionMm > 5.2 优先判本件拒收并转回程；否则 PositionMm ≥ 4.8 且 ForceN ≥ 800.0 时进入保持。ForceN > 1000.0 按 R09 优先报故障，不得为达到深度继续压入。接近/力控的状态进入和输出变化都遵循 R03。

## R06 保持与质量历史

保持阶段需持续满足 ForceN ≥ 800.0 且 PositionMm 在闭区间 [4.8,5.2]。任一扫描违反这个窗口，立即记录本件拒收并回程；窗口违反优先于保持时间完成。窗口连续满足达到 300 ms 后回程，本件保持合格。ForceN > 1000.0 仍先作为故障处理。拒收历史一旦建立，在本件回程与松夹期间保持，不能因测量恢复正常而改回合格。

## R07 回程、松夹与交接

回程收到 RamTop 后进入松夹；松夹请求只在松夹阶段且当前 RamTop 成立时发出。松夹收到 ClampOpen 后，按本件既定质量进入 90 或 91。只在进入 90 时 GoodCount 加一，进入 91 时 RejectCount 加一，保持完成不重复计数。两种完成均需 CycleAck 且 WorkpiecePresent 为假才回等待，确认调用不同时启动新周期。确认或故障复位不清累计数。

## R08 时限与边界

夹紧、接近、力控压入、回程、松夹分别在没有正常进展而等待达到或超过 3000 ms 时故障，代码为 110、120、130、150、160。正常进展在时限边界优先于超时。保持阶段按 R06 的 300 ms 成功或窗口失败离开；其 3000 ms 后备超时代码为 140，但正常窗口判定和 300 ms 完成均优先。不同工序时间不串算，进入阶段时重新开始等待。

## R09 全局诊断优先级

调用开始未处于故障时，按开始阶段及当前输入检查下列条件，锁存最先成立项，本次不执行正常转换：

1. SafetyOK 为假：1。
2. 正在执行周期工序且 StopCmd 为真：2，等待/完成不触发。
3. 正在执行周期工序且 AutoMode 为假：3，等待/完成不触发。
4. CycleMs 不在闭区间 1–100：4。
5. PositionMm 为 NaN 或正负无穷：900。
6. ForceN 为 NaN 或正负无穷：901。
7. AirOK 为假：5。
8. ClampClosed 与 ClampOpen 同时成立：6。
9. DriveAlarm 为真：30。
10. 接近、力控、保持、回程期间 ClampClosed 为假：31。
11. 夹紧、接近、力控、保持期间 WorkpiecePresent 为假：32。
12. 接近、力控、保持期间 ForceN > 1000.0：33；等于上限不故障。

## R10 故障与复位

故障锁存首个代码，禁止自动接近、继续加力、回程或松夹，不在发生故障的同扫描接受复位。故障中所有动作请求为假，力设定零，QualityOK/QualityNOK 均为假，不能把故障伪装为质量完成。

已处于故障时，仅在 ResetCmd、SafetyOK、AirOK、RamTop、DriveReady、ClampOpen 为真，DriveAlarm、ClampClosed 为假，并且 PositionMm、ForceN 都有限时恢复等待。恢复清故障及本件拒收历史，保留计数，不发自动脱困动作。本条不额外要求 AutoMode、StartCmd、CycleAck、WorkpiecePresent、CycleMs 或质量窗口；复位调用不开始新周期。

## R11 完整输出

ClampCloseCmd 在夹紧、接近、力控、保持、回程五阶段为真；ClampOpenCmd 遵循 R07。ApproachCmd 只在接近，ForceModeCmd 只在力控和保持，RetractCmd 只在回程。ForceSetpointN 在力控及保持为 900.0，其余为 0.0。

Busy 只在周期工序，CycleDone 在 90/91，Fault 在 999，FaultCode 无故障时为零，QualityOK 只在 90，QualityNOK 只在 91。每次写全输出，未要求的动作置 FALSE。禁止同时夹紧/松夹、接近/回程、力控/回程、QualityOK/QualityNOK；接近和力控必须有夹紧及工件在位，松夹请求必须有 RamTop。

## R12 数值与实现自由

REAL 为 IEEE 754 binary32，最近值、偶数舍入；包含 NaN、正负无穷、正负零及次正规数，比较边界按 binary32 常量解释，不改用 LREAL 或快速浮点。DINT 是有符号 32 位模运算。私有计时、边沿与质量历史无需公开，不能把它们的某种存储方式作为任务要求。
