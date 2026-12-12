## R01 交付与接口

编写 IEC 61131-3 ST 功能块 DUT。仅提交完整 ST，注释使用 (* ... *)，不包含 PROGRAM、CONFIGURATION、内联 C 或厂商专有语法。内部变量、辅助块、阶段表示和存储布局自由，标识符不得与 IEC 类型、内置函数产生大小写不敏感重名。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、AirOK、ClampClosed、ClampOpen、HornHome、HornContact、GeneratorReady、SonicsActive、GeneratorAlarm。DINT 输入 CycleMs，单位 ms。REAL 输入 ForceN（单位 N）、EnergyJ（单位 J）、CollapseMm（单位 mm）。

BOOL 输出：Busy、CycleDone、Fault、ClampCloseCmd、ClampOpenCmd、HornDown、HornUp、ForceHold、SonicsCmd、EnergyReset、QualityOK、QualityNOK。DINT 输出：StateCode、FaultCode、GoodCount、RejectCount。REAL 输出：ForceSetpointN。

SafetyOK 是外部独立保护系统许可；监督动作请求不等于执行器真实动作反馈。机械保持、独立联锁、驱动内部闭环及化学/热力过程的实体安全由外部系统承担。本任务只评价规定的接口轨迹，不表示现场安全认证。

## R02 工艺与设备分工

夹持总成 → 焊头接触 → 触发力与能量清零 → 超声能量终止/塌陷量判定 → 确认超声关闭 → 无超声保压 → 回程 → 合格分流。

专用超声发生器控制器负责能量闭环、频率跟踪和内部保护，PLC 负责夹具监督、焊头位置请求、力/能量/塌陷量采样及合格判定。HornDown 是焊头下降请求，HornUp 是焊头上升请求，HornHome 表示焊头回到安全位置，HornContact 表示焊头与工件接触。SonicsActive 表示超声发生器正在输出能量，GeneratorReady 表示发生器就绪，GeneratorAlarm 表示发生器故障。ClampClosed 表示夹具闭合，ClampOpen 表示夹具打开。WorkpiecePresent 表示工件在位。CycleAck 表示取件确认。

## R03 初值与扫描语义

新实例从等待阶段开始，故障码和计数为零。公开 HMI 码固定为：等待 0、夹持 10、焊头接近 20、力确认清零 30、超声终止 40、确认关闭 45、保压 50、回程 60、松夹判定 70、合格 90、不合格 91、锁存故障 999。91 为本工艺的拒收完成码，按已规定的质量分流进入；首次进入时 RejectCount 增加一次，完成保持期间不重复计数。

每次调用最多推进一个正常工序，所有动作和状态输出反映本次调用结束时的阶段。新进入工序的调用不计入该工序后续等待时间；从下一次调用累计 CycleMs。等待、完成和故障没有工序超时。内部变量名称、计时和边沿存储方式不属于公开接口。

## R04 新周期启动

只在等待阶段接受新的 StartCmd 上升沿，同时要求 AutoMode、WorkpiecePresent、ClampOpen、HornHome、GeneratorReady 成立，SonicsActive 不成立。全局故障仍优先。未满足条件的启动不排队，持续按住不重复触发；在故障或恢复中按住的启动也必须释放后再按才能开始。

## R05 夹持与焊头接触

接受周期后夹持，收到 ClampClosed 才进入焊头接近阶段。焊头接近阶段收到 HornContact 确认后进入力确认阶段。不能在一次调用中跨过这些阶段。

## R06 力确认与能量清零

力确认阶段要求 ForceN 大于或等于 200.0 N 且 EnergyJ 等于 0.0 J，满足后进入超声终止阶段。EnergyReset 仅在力确认阶段且 SonicsActive 为假时请求，用于清零能量计数器。

## R07 超声能量终止与判定

超声终止阶段根据能量和塌陷量判定合格或不合格：
1. 若 EnergyJ 大于或等于 600.0 J 且 CollapseMm 在 0.3 mm 至 0.6 mm 之间（含边界），判定为合格，进入确认关闭阶段。
2. 若 EnergyJ 大于或等于 600.0 J 但塌陷量不在上述范围，判定为不合格，进入确认关闭阶段。
3. 若等待时间达到 1000 ms 且未满足上述条件，判定为不合格，进入确认关闭阶段。
4. 若等待时间达到 3000 ms 且未满足上述条件，锁存故障码 140。

合格判定一经确认，在放料成功前故障仍保留合格标记；不合格判定一经确认，在放料成功前故障仍保留不合格标记。

## R08 确认超声关闭

确认关闭阶段等待 SonicsActive 为假，表示超声发生器已停止输出能量。收到确认后进入保压阶段。若等待时间达到 3000 ms 仍未确认，锁存故障码 145。

## R09 无超声保压固化

保压阶段持续 500 ms 后进入回程阶段。若等待时间达到 3000 ms 仍未完成保压，锁存故障码 150。保压期间 ForceHold 为真，ForceSetpointN 为 250.0 N。

## R10 焊头回程

回程阶段发出 HornUp 请求，收到 HornHome 确认后进入松夹判定阶段。若等待时间达到 3000 ms 仍未确认，锁存故障码 160。HornUp 仅在回程阶段且 SonicsActive 为假时请求。

## R11 松夹与合格分流

松夹判定阶段根据合格标记分流：
1. 若 ClampOpen 为真且合格标记为真，进入合格阶段。
2. 若 ClampOpen 为真且合格标记为假，进入不合格阶段，并设置不合格标记。
3. 若等待时间达到 3000 ms 仍未确认，锁存故障码 170。

ClampOpenCmd 仅在松夹判定阶段且 HornHome 为真、SonicsActive 为假时请求。

## R12 完成交接

合格阶段需 CycleAck 且 WorkpiecePresent 为假才回等待；确认调用不同时接受新周期。GoodCount 只在进入合格阶段时增加一次，持续合格不得重复增加。不合格阶段需 CycleAck 且 WorkpiecePresent 为假才回等待；确认调用不同时接受新周期。RejectCount 只在进入不合格阶段时增加一次，持续不合格不得重复增加。计数不因确认或故障复位清零。

## R13 工艺指令与输出

ForceSetpointN 在力确认、超声终止、确认关闭、保压阶段为 250.0 N，其余阶段为 0.0 N。

ClampCloseCmd 在夹持、焊头接近、力确认、超声终止、确认关闭、保压、回程阶段为真；ClampOpenCmd 遵循 R11。HornDown 仅在焊头接近阶段为真；HornUp 遵循 R10。ForceHold 在力确认、超声终止、确认关闭、保压阶段为真。SonicsCmd 仅在超声终止阶段为真；EnergyReset 遵循 R06。QualityOK 仅在合格阶段为真；QualityNOK 仅在不合格阶段为真。未要求的 BOOL 动作每次都写 FALSE，不能保留旧命令。

## R14 工序时限

夹持、焊头接近、力确认、超声终止、确认关闭、保压、回程、松夹判定各允许等待 3000 ms，超时代码依次为 110、120、130、140、145、150、160、170。累计到达或超过时限且没有该阶段正常完成反馈时锁存超时；正常反馈恰在时限调用到达时先接受反馈。不同工序不串算时间，全局故障先于正常反馈和超时。

## R15 全局诊断顺序

若调用开始时还未处于锁存故障，按调用开始时的阶段和当前采样输入依次检查，第一项成立即锁存，当前扫描不再正常推进：

1. SafetyOK 为假：1。
2. 周期工序执行中 StopCmd 为真：2；等待或完成不触发此项。
3. 周期工序执行中 AutoMode 为假：3；等待或完成不触发此项。
4. CycleMs 不在 1–100 ms（含边界）：4。
5. ForceN 为 NaN 或正负无穷：900。
6. EnergyJ 为 NaN 或正负无穷：901。
7. CollapseMm 为 NaN 或正负无穷：902。
8. AirOK 为假：5。
9. ClampClosed 与 ClampOpen 同时为真：6。
10. HornHome 与 HornContact 同时为真：10。
11. GeneratorAlarm 为真：11。
12. 焊头接近、力确认、超声终止、确认关闭、保压、回程期间 ClampClosed 为假：12。
13. 夹持、焊头接近、力确认、超声终止、确认关闭、保压期间 WorkpiecePresent 为假：13。
14. 力确认、超声终止、确认关闭、保压期间 HornContact 为假：14。
15. 超声终止、确认关闭、保压期间 ForceN 小于 150.0 N：15。
16. ForceN 大于 400.0 N 或 CollapseMm 大于 0.8 mm：16。
17. 等待、夹持、焊头接近、力确认、保压、回程、松夹判定、合格、不合格期间 SonicsActive 为真：17。
18. 力确认、超声终止期间 GeneratorReady 为假：18。
19. ForceN 小于 0.0 N 或 EnergyJ 小于 0.0 J 或 CollapseMm 小于 0.0 mm：19。

## R16 故障保持

保持首个 FaultCode，后续诊断不覆盖。故障中夹紧、松夹和加工请求输出为假，速度及进给指令为零；不由 PLC 发起自动退丝、松夹或重新加工。发生新故障的同一次调用，即使 ResetCmd 同时为真也不能立刻清除该故障。

## R17 外部恢复

只在调用开始已经处于锁存故障时接受人工复位。ResetCmd 必须成立，并且以下条件必须全部按所列逻辑满足：（（SafetyOK成立，并且AirOK成立，并且ClampOpen成立，并且ClampClosed不成立，并且HornHome成立，并且HornContact不成立，并且GeneratorReady成立，并且SonicsActive不成立，并且GeneratorAlarm不成立），并且ForceN为有限 binary32 数，并且EnergyJ为有限 binary32 数，并且CollapseMm为有限 binary32 数）。满足时清除故障码，返回 装配件与焊接单元原位（HMI 0）。不额外增加其他输入条件；条件不满足则保持原故障。

有效复位将本周期的事件历史恢复为尚未发生，本批计量值和进度记录恢复为零；累计 GoodCount、RejectCount 保留。本次恢复调用不再处理正常工序或新启动，启动沿仍被观察并消耗。后续非故障调用重新按全局诊断规则检查，非法周期或测量输入不因前次成功恢复而永久豁免。

## R18 状态、数值和互锁约定

Busy 只表示上述五个周期工序；CycleDone 只在完成；Fault 只在锁存故障；FaultCode 在无故障时为零。StateCode、计数及全部输出每次完整更新。

REAL 使用 IEEE 754 binary32，按最近值、偶数舍入；包含 NaN、正负无穷、正负零及次正规数，不用 LREAL 或快速浮点替代。DINT 按有符号 32 位模运算。夹紧与松夹不得同时请求；HornDown 必须有夹紧和工件在位；HornUp 必须有刀具回位且加工非 Busy。

## R98 扫描与边界的共同约定

新实例从等待阶段开始，故障码、累计计数和本批数值记录为零，本周期事件历史均为尚未发生。每个调用只使用一次采样输入。开始时已故障则只处理所列恢复条件；否则先按故障列表的先后顺序锁存第一个全局诊断，命中时不再正常推进。未发生全局故障才处理正常工艺，正常完成反馈或已规定的质量判定优先于同阶段等待超时；一调用最多接受一个工艺阶段规则。

各项时限在累计等待达到或超过门槛时成立，恰好相等也属于到期；不能把“超过”理解为必须再多等一个扫描。进入阶段的扫描不计入新阶段等待，从下一调用开始累加 CycleMs；没有阶段变化的事件确认不清等待时间。各阶段不得串用计时。所有输出在调用末尾按已接受事件和同一采样输入完整更新。

每个扫描都观察启动沿，包括故障和恢复扫描。未被接受的启动不排队，保持按下不能在恢复后自行开始。新故障不能在同一扫描被复位；完成交接和新启动也不能合并为同一调用。累计合格/拒收计数仅在相应完成阶段被新进入时加一，交接及人工复位不清零。REAL 阈值按 binary32 最近偶数舍入解释，DINT 运算遵循有符号32位模语义。
