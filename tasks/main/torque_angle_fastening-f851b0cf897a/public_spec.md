## R01 交付与接口

编写 IEC 61131-3 ST 功能块 DUT。仅提交完整 ST，注释使用 (* ... *)，不包含 PROGRAM、CONFIGURATION、内联 C 或厂商专有语法。内部存储和控制结构可自行选择，标识符不得与 IEC 类型、内置函数产生大小写不敏感重名。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、AirOK、ClampClosed、ClampOpen、ToolHome、ToolEngaged、BitPresent、UnitReady、UnitBusy、UnitDone、UnitStopped、UnitAlarm。DINT 输入 CycleMs，单位 ms。REAL 输入 TorqueNm，单位 N·m；AngleDeg，单位度。

BOOL 输出：Busy、CycleDone、Fault、ClampCloseCmd、ClampOpenCmd、ToolDownCmd、ToolUpCmd、UnitExecute、UnitAbort、UnitAck、QualityOK、QualityNOK。DINT 输出：StateCode、FaultCode、GoodCount、RejectCount。REAL 输出：TargetTorqueNm。

## R02 设备分工与工艺背景

本任务描述一个总成扭矩控制与转角监测拧紧工位。专用拧紧控制器负责主轴驱动、扭矩/转角闭环及内部保护，PLC 负责夹具监督、套筒位置管理及请求/应答握手。SafetyOK 来自独立保护系统，本任务不实现安全控制器。机械保持、独立联锁及驱动内部闭环由外部系统承担，本任务仅评价规定的接口轨迹。

工艺流程为：夹紧总成 → 套筒啮合 → 拧紧程序 Busy 握手 → 扭矩控制/转角窗口判定 → 确认停转 → 退出套筒 → 松夹及 OK/NOK 分流。

## R03 初值与扫描语义

新实例从等待阶段开始，故障码和计数为零。公开 HMI 码固定为：等待 0、夹紧 10、套筒下行 20、请求拧紧并等待接收 30、等待加工完成 40、确认停转 50、套筒退出 60、松夹 70、合格完成 90、拒收完成 91、锁存故障 999。

每次调用最多推进一个正常工序，所有动作和状态输出反映本次调用结束时的阶段。新进入工序的调用不计入该工序后续等待时间；从下一次调用累计 CycleMs。等待、完成和故障没有工序超时。内部变量名称、计时和边沿存储方式不属于公开接口。

## R04 新周期启动

只在等待阶段接受新的 StartCmd 上升沿，同时要求 AutoMode、WorkpiecePresent、ClampOpen、ToolHome、BitPresent、UnitReady 成立，UnitBusy、UnitDone 均不成立，且 UnitStopped 成立。全局故障仍优先。未满足条件的启动不排队，持续按住不重复触发；在故障或恢复中按住的启动也必须释放后再按才能开始。

接受周期时，记录“是否合格”和“是否拒收”两个历史标志均初始化为不成立。

## R05 夹紧与套筒啮合

接受周期后进入夹紧阶段，发出夹紧请求。收到 ClampClosed 确认后进入套筒下行阶段。套筒下行阶段发出 ToolDownCmd，收到 ToolEngaged 确认后进入请求拧紧阶段。若套筒下行阶段等待达到或超过 3000 ms 未收到 ToolEngaged，锁存故障码 120。若夹紧阶段等待达到或超过 3000 ms 未收到 ClampClosed，锁存故障码 110。

## R06 拧紧握手与质量判定

请求拧紧阶段发出 UnitExecute，保持至 UnitBusy 确认，随后撤销 UnitExecute 并进入等待加工完成阶段。若请求阶段等待达到或超过 3000 ms 未收到 UnitBusy，锁存故障码 130。

等待加工完成阶段，必须同时满足 UnitDone 和非 UnitBusy 才视为完成反馈。此时根据 TorqueNm 和 AngleDeg 判定质量：
- 若 TorqueNm 在 11.0 至 13.0 N·m（含边界）且 AngleDeg 在 180.0 至 360.0 度（含边界），判定为合格，记录“是否合格”标志为成立。
- 若 UnitDone 和非 UnitBusy 成立但扭矩或转角不在上述合格窗口内，判定为拒收，记录“是否拒收”标志为成立。

若等待加工完成阶段达到或超过 3000 ms 未收到完成反馈，锁存故障码 140。

## R07 停转确认与套筒退出

完成判定后进入确认停转阶段，等待 UnitStopped 信号。若达到或超过 3000 ms 未收到 UnitStopped，锁存故障码 150。收到 UnitStopped 后进入套筒退出阶段，发出 ToolUpCmd。若达到或超过 3000 ms 未收到 ToolHome，锁存故障码 160。收到 ToolHome 后进入松夹阶段。

## R08 松夹与完成交接

松夹阶段发出 ClampOpenCmd，仅在 ToolHome 为真且 UnitStopped 为真时发出。收到 ClampOpen 确认后，根据历史标志分流：
- 若“是否合格”标志成立且“是否拒收”标志不成立，进入合格完成阶段 90，GoodCount 增加一次。
- 否则进入拒收完成阶段 91，RejectCount 增加一次。

若松夹阶段达到或超过 3000 ms 未收到 ClampOpen，锁存故障码 170。

完成阶段需 CycleAck 且 WorkpiecePresent 为假才回等待；确认调用不同时接受新周期。计数不因确认或故障复位清零。

## R09 工艺指令与输出

TargetTorqueNm 在请求拧紧和等待加工完成阶段为 12.0 N·m，其余阶段为 0.0 N·m。

ClampCloseCmd 在夹紧、套筒下行、请求拧紧、等待加工完成、确认停转、套筒退出阶段为真；ClampOpenCmd 遵循 R08。ToolDownCmd 仅在套筒下行阶段为真；ToolUpCmd 仅在套筒退出阶段且 UnitStopped 为真时为真。UnitExecute 仅在请求拧紧阶段为真；UnitAbort 仅在锁存故障时为真。UnitAck 在 CycleAck 为真且处于等待、合格完成或拒收完成阶段时为真。QualityOK 仅在合格完成阶段为真；QualityNOK 仅在拒收完成阶段为真。未要求的 BOOL 动作每次都写 FALSE，不能保留旧命令。

## R10 全局诊断顺序

若调用开始时还未处于锁存故障，按调用开始时的阶段和当前采样输入依次检查，第一项成立即锁存，当前扫描不再正常推进：

1. SafetyOK 为假：1。
2. 周期工序执行中 StopCmd 为真：2；等待或完成不触发此项。
3. 周期工序执行中 AutoMode 为假：3；等待或完成不触发此项。
4. CycleMs 小于等于 0 或大于 100 ms：4。
5. TorqueNm 为 NaN 或正负无穷：900。
6. AngleDeg 为 NaN 或正负无穷：901。
7. AirOK 为假：5。
8. ClampClosed 与 ClampOpen 同时为真：6。
9. ToolHome 与 ToolEngaged 同时为真：84。
10. UnitAlarm 为真：85。
11. 套筒下行、请求拧紧、等待加工完成、确认停转、套筒退出阶段 ClampClosed 为假：86。
12. 夹紧、套筒下行、请求拧紧、等待加工完成、确认停转阶段 WorkpiecePresent 为假：87。
13. 套筒下行、请求拧紧、等待加工完成阶段 BitPresent 为假：88。
14. 请求拧紧、等待加工完成阶段 ToolEngaged 为假：89。
15. 套筒下行、请求拧紧、等待加工完成阶段 TorqueNm 大于 15.0 N·m：92。
16. 请求拧紧阶段 UnitDone 为真但 UnitBusy 为假：93，表示未接收请求便出现旧完成信号。
17. 等待加工完成阶段 UnitBusy、UnitDone 均为假：94，表示过程无完成确认却消失。
18. TorqueNm 小于 0.0 或 AngleDeg 小于 0.0：95。

## R11 故障保持

保持首个 FaultCode，后续诊断不覆盖。故障中 UnitAbort 为真，夹紧、松夹和加工请求输出为假，速度及进给指令为零；不由 PLC 发起自动退丝、松夹或重新加工。发生新故障的同一次调用，即使 ResetCmd 同时为真也不能立刻清除该故障。

## R12 外部恢复

只在调用开始已经处于锁存故障时接受人工复位。ResetCmd 必须成立，并且以下条件必须全部按所列逻辑满足：（（SafetyOK成立，并且AirOK成立，并且ToolHome成立，并且ToolEngaged不成立，并且UnitStopped成立，并且UnitBusy不成立，并且UnitAlarm不成立，并且ClampOpen成立，并且ClampClosed不成立，并且TorqueNm不小于0.0，并且AngleDeg不小于0.0），并且TorqueNm为有限 binary32 数，并且AngleDeg为有限 binary32 数）。满足时清除故障码，返回 装件与拧紧单元就绪（HMI 0）。不额外增加其他输入条件；条件不满足则保持原故障。

有效复位将本周期的事件历史恢复为尚未发生，本批计量值和进度记录恢复为零；累计 GoodCount、RejectCount 保留。本次恢复调用不再处理正常工序或新启动，启动沿仍被观察并消耗。后续非故障调用重新按全局诊断规则检查，非法周期或测量输入不因前次成功恢复而永久豁免。

## R13 状态、数值和互锁约定

Busy 只表示上述五个周期工序（夹紧、套筒下行、请求拧紧、等待加工完成、确认停转、套筒退出、松夹）；CycleDone 只在合格完成或拒收完成；Fault 只在锁存故障；FaultCode 在无故障时为零。StateCode、计数及全部输出每次完整更新。

REAL 使用 IEEE 754 binary32，按最近值、偶数舍入；包含 NaN、正负无穷、正负零及次正规数，不用 LREAL 或快速浮点替代。DINT 按有符号 32 位模运算。夹紧与松夹不得同时请求；UnitExecute 必须有夹紧和工件在位；松夹必须有刀具回位且加工非 Busy。

## R98 扫描与边界的共同约定

新实例从等待阶段开始，故障码、累计计数和本批数值记录为零，本周期事件历史均为尚未发生。每个调用只使用一次采样输入。开始时已故障则只处理所列恢复条件；否则先按故障列表的先后顺序锁存第一个全局诊断，命中时不再正常推进。未发生全局故障才处理正常工艺，正常完成反馈或已规定的质量判定优先于同阶段等待超时；一调用最多接受一个工艺阶段规则。

各项时限在累计等待达到或超过门槛时成立，恰好相等也属于到期；不能把“超过”理解为必须再多等一个扫描。进入阶段的扫描不计入新阶段等待，从下一调用开始累加 CycleMs；没有阶段变化的事件确认不清等待时间。各阶段不得串用计时。所有输出在调用末尾按已接受事件和同一采样输入完整更新。

每个扫描都观察启动沿，包括故障和恢复扫描。未被接受的启动不排队，保持按下不能在恢复后自行开始。新故障不能在同一扫描被复位；完成交接和新启动也不能合并为同一调用。累计合格/拒收计数仅在相应完成阶段被新进入时加一，交接及人工复位不清零。REAL 阈值按 binary32 最近偶数舍入解释，DINT 运算遵循有符号32位模语义。
