# 铝型材圆锯双侧夹持切断单元：公开工艺需求

## R01 交付与接口

编写 IEC 61131-3 ST 功能块 DUT，辅助 FB 在 DUT 前声明。只提交完整 ST，注释使用 (* ... *)，不包含 PROGRAM、CONFIGURATION、内联 C 或厂家专有语法。内部存储和控制结构可自行选择，标识符不得与 IEC 类型、内置函数产生大小写不敏感重名。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、AirOK、EnclosureClosed、ToolingQualified、LengthPositioned、StockSupported、PartSupported、StockClampClosed、StockClampOpen、PartClampClosed、PartClampOpen、SawHome、SawAtEnd、AxisStopped、BladeAtSpeed、BladeStopped、BladeAlarm、ExtractionReady、ExtractionFlowOK、ExtractionStopped、LubricationOK、CutThrough。DINT 输入 CycleMs，单位 ms。REAL 输入 SawTravelMm、BladeSpeedRpm、CutPowerKW、StockReliefMm、PartReliefMm。

BOOL 输出：Busy、CycleDone、Fault、StockClampCloseCmd、PartClampCloseCmd、StockClampOpenCmd、PartClampOpenCmd、BladeRun、ExtractionCmd、LubricationCmd、SawCutCmd、SawReturnCmd、StockRelieveCmd、PartRelieveCmd、RestoreKerfCmd、AbortCmd、QualityOK、QualityNOK、Quarantine。DINT 输出：StateCode、FaultCode、GoodCount、RejectCount。

## R02 设备分工

专用运动控制器负责锯片主轴驱动、进给同步、排屑润滑泵控制及内部保护，PLC 负责夹持监督、工艺握手、质量判定及故障管理。SafetyOK 来自独立保护系统，本任务不实现安全控制器。机械保持、独立联锁及驱动内部闭环由外部系统承担，本任务只评价规定的接口轨迹。

## R03 初值与扫描语义

新实例从等待阶段开始，故障码和计数为零。新实例或故障恢复后，切削观测、分离确认、切削合格、拒收锁存、锯缝扩大、退锯完成这六个工艺事件记录均初始化为不成立。

每次调用最多推进一个正常工序，所有动作和状态输出反映本次调用结束时的阶段。新进入工序的调用不计入该工序后续等待时间；从下一次调用累计 CycleMs。等待、完成和故障没有工序超时。内部变量名称、计时和边沿存储方式不属于公开接口。

## R04 工艺过程

### 准备与启动
仅在等待阶段接受新的启动请求，要求自动模式、工件在位、长度定位、工装合格、原料及切断件支承有效、两侧夹持处于松开状态、锯片位于原点且未处于终点、锯行程不超过0.05mm、轴静止、两侧让刀量不超过0.05mm、锯片静止且转速不超过1.0rpm、排屑停止、未出现切透信号。接受启动后进入夹紧阶段，同时重置所有工艺事件记录。

### 夹紧与启动
进入夹紧阶段后，需同时确认原料夹持闭合且未松开、切断件夹持闭合且未松开、工件在位、原料及切断件支承有效，方可进入启动排屑润滑阶段。夹紧阶段等待时间达到4000ms仍未满足确认条件时，锁存故障码110。

### 切削准备
启动排屑润滑阶段需确认锯片达到转速（1800.0-2200.0rpm之间）、未静止、排屑流量正常、润滑正常，方可进入切断进给阶段。启动排屑润滑阶段等待时间达到4000ms仍未满足确认条件时，锁存故障码120。

### 切断与质量判定
切断进给阶段，若行程在10.0-20.0mm之间、切削功率在0.3-1.2kW之间且此前未观测到切削负载，则记录切削观测事件，保持当前阶段。若锯片到达终点、行程大于等于40.0mm、轴静止、出现切透信号且此前已观测到切削负载，则记录分离确认和切削合格，进入停锯阶段。若锯片到达终点、行程大于等于40.0mm、轴静止、出现切透信号但此前未观测到切削负载，则记录分离确认和拒收锁存，进入停锯阶段。切断进给阶段等待时间达到15000ms仍未满足确认条件时，锁存故障码130。

### 停锯与退让
停锯阶段需确认锯片静止、未处于转速状态且转速不超过1.0rpm，方可进入两侧退让阶段。停锯阶段等待时间达到4000ms仍未满足确认条件时，锁存故障码140。

两侧退让阶段需确认原料让刀量大于等于0.5mm且切断件让刀量大于等于0.5mm，记录锯缝扩大事件，进入保持间隙退锯阶段。两侧退让阶段等待时间达到4000ms仍未满足确认条件时，锁存故障码150。

### 退锯与恢复
保持间隙退锯阶段需确认锯片回到原点、未处于终点、行程不超过0.05mm、轴静止，记录退锯完成事件，进入恢复滑台阶段。保持间隙退锯阶段等待时间达到4000ms仍未满足确认条件时，锁存故障码160。

恢复滑台阶段需确认原料让刀量不超过0.05mm且切断件让刀量不超过0.05mm，方可进入等待排屑停止阶段。恢复滑台阶段等待时间达到4000ms仍未满足确认条件时，锁存故障码170。

### 完成交接
等待排屑停止阶段需确认排屑停止、锯片静止、未处于转速状态且转速不超过1.0rpm，方可进入松夹分流阶段。等待排屑停止阶段等待时间达到4000ms仍未满足确认条件时，锁存故障码180。

松夹分流阶段，若两侧夹持均松开且存在拒收锁存记录，则进入拒收完成阶段91。若两侧夹持均松开、存在切削合格和退锯完成记录且无拒收锁存，则进入合格完成阶段90。松夹分流阶段等待时间达到4000ms仍未满足确认条件时，锁存故障码185。

合格完成阶段需CycleAck且工件不在位才回等待阶段，GoodCount仅在进入该阶段时增加一次。拒收完成阶段需CycleAck且工件不在位才回等待阶段，RejectCount仅在进入该阶段时增加一次。计数不因确认或故障复位清零。

## R05 全局诊断顺序

若调用开始时还未处于锁存故障，按调用开始时的阶段和当前采样输入依次检查，第一项成立即锁存，当前扫描不再正常推进：

1. SafetyOK 为假：1。
2. 工艺执行中 StopCmd 为真：2；等待或完成不触发此项。
3. 工艺执行中 AutoMode 为假：3；等待或完成不触发此项。
4. CycleMs 小于等于 0 或大于 100：4。
5. SawTravelMm 为 NaN 或无穷：900。
6. BladeSpeedRpm 为 NaN 或无穷：901。
7. CutPowerKW 为 NaN 或无穷：902。
8. StockReliefMm 为 NaN 或无穷：903。
9. PartReliefMm 为 NaN 或无穷：904。
10. AirOK、EnclosureClosed、BladeAlarm、ExtractionReady 中任一异常：5。
11. ToolingQualified 为假：6。
12. 夹持、锯片位置或转速反馈矛盾：10。
13. BladeStopped 为真但 BladeSpeedRpm 大于 1.0：11。
14. 运动、速度或负载超出包络范围：12。
15. 工艺执行中工件或支承丢失：13。
16. 工艺执行中夹持状态异常：14。
17. 切断进给阶段切削条件丢失：15。
18. 非退让阶段让刀量异常：16。
19. 退让或处理阶段锯片重启：17。
20. 停锯或退让阶段切透确认丢失：18。
21. 退锯阶段锯缝闭合：19。
22. 恢复或处理阶段锯片未净空：20。
23. 启动前锯片位置或切透信号异常：21。
24. 切断进给阶段过早切透：22。
25. 启动或切断阶段长度定位丢失：23。

## R06 故障保持与恢复

只在调用开始已经处于锁存故障时接受人工复位。ResetCmd 必须成立，并且以下条件必须全部按所列逻辑满足：（（SafetyOK成立，并且AirOK成立，并且EnclosureClosed成立，并且ToolingQualified成立，并且BladeAlarm不成立，并且ExtractionReady成立，并且ExtractionStopped成立，并且StockClampOpen成立，并且PartClampOpen成立，并且StockClampClosed不成立，并且PartClampClosed不成立，并且WorkpiecePresent不成立，并且CutThrough不成立，并且SawHome成立，并且SawAtEnd不成立，并且SawTravelMm不大于0.05，并且AxisStopped成立，并且StockReliefMm不大于0.05，并且PartReliefMm不大于0.05，并且BladeStopped成立，并且BladeAtSpeed不成立，并且BladeSpeedRpm不大于1.0），并且SawTravelMm为有限 binary32 数，并且BladeSpeedRpm为有限 binary32 数，并且CutPowerKW为有限 binary32 数，并且StockReliefMm为有限 binary32 数，并且PartReliefMm为有限 binary32 数）。满足时清除故障码，返回 原料按本件长度预定位、两侧支承及锯片工装确认（HMI 0）。不额外增加其他输入条件；条件不满足则保持原故障。

有效复位将本周期的事件历史恢复为尚未发生，本批计量值和进度记录恢复为零；累计 GoodCount、RejectCount 保留。本次恢复调用不再处理正常工序或新启动，启动沿仍被观察并消耗。后续非故障调用重新按全局诊断规则检查，非法周期或测量输入不因前次成功恢复而永久豁免。

## R07 动作与状态输出

StateCode 每扫描取当前工艺阶段码。Busy 在工艺执行阶段（非等待、完成、故障）为真。CycleDone 在合格或拒收完成阶段为真。Fault 在锁存故障阶段为真。FaultCode 取首个锁存故障码。GoodCount 和 RejectCount 累计相应次数。

StockClampCloseCmd 和 PartClampCloseCmd 在夹紧至恢复滑台阶段为真。StockClampOpenCmd 和 PartClampOpenCmd 仅在松夹分流阶段且所有运动净空、排屑停止、支承有效时请求。BladeRun 仅在启动排屑润滑和切断进给阶段，且夹持、支承、防护、让刀量确认时请求。ExtractionCmd 在启动排屑润滑至恢复滑台阶段为真。LubricationCmd 在启动排屑润滑和切断进给阶段为真。SawCutCmd 仅在切断进给阶段，且所有切削条件满足、行程未达终点时请求。StockRelieveCmd 和 PartRelieveCmd 仅在两侧退让阶段，且停锯、切透确认、分离记录存在时请求。SawReturnCmd 仅在保持间隙退锯阶段，且让刀量足够、分离记录存在时请求。RestoreKerfCmd 仅在恢复滑台阶段，且锯片净空、停锯、夹持确认时请求。AbortCmd 仅在锁存故障阶段为真。QualityOK 仅在合格完成阶段为真。QualityNOK 仅在拒收完成阶段为真。Quarantine 在存在拒收锁存记录，或故障状态下存在切削观测或分离确认记录时为真。未要求的 BOOL 动作每次都写 FALSE，不能保留旧命令。

## R08 数值与时间语义

REAL 使用 IEEE 754 binary32，按最近值、偶数舍入；包含 NaN、正负无穷、正负零及次正规数，不用 LREAL 或快速浮点替代。DINT 按有符号 32 位模运算。夹紧与松夹不得同时请求；SawCutCmd 必须有夹紧和工件在位；退让必须有停锯和切透确认。

## R98 扫描与边界的共同约定

新实例从等待阶段开始，故障码、累计计数和本批数值记录为零，本周期事件历史均为尚未发生。每个调用只使用一次采样输入。开始时已故障则只处理所列恢复条件；否则先按故障列表的先后顺序锁存第一个全局诊断，命中时不再正常推进。未发生全局故障才处理正常工艺，正常完成反馈或已规定的质量判定优先于同阶段等待超时；一调用最多接受一个工艺阶段规则。

各项时限在累计等待达到或超过门槛时成立，恰好相等也属于到期；不能把“超过”理解为必须再多等一个扫描。进入阶段的扫描不计入新阶段等待，从下一调用开始累加 CycleMs；没有阶段变化的事件确认不清等待时间。各阶段不得串用计时。所有输出在调用末尾按已接受事件和同一采样输入完整更新。

每个扫描都观察启动沿，包括故障和恢复扫描。未被接受的启动不排队，保持按下不能在恢复后自行开始。新故障不能在同一扫描被复位；完成交接和新启动也不能合并为同一调用。累计合格/拒收计数仅在相应完成阶段被新进入时加一，交接及人工复位不清零。REAL 阈值按 binary32 最近偶数舍入解释，DINT 运算遵循有符号32位模语义。
