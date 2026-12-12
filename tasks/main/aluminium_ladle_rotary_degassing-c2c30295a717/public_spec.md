## R01 交付与接口

编写 IEC 61131-3 ST 功能块 DUT，辅助 FB 在 DUT 前声明。只提交完整 ST，注释使用 (* ... *)，不包含 PROGRAM、CONFIGURATION、内联 C 或厂家专有语法。内部存储和控制结构可自行选择，标识符不得与 IEC 类型、内置函数产生大小写不敏感重名。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、LadleLocated、LadleQualified、AlloyMatched、RecipeQualified、RotorDryPreheated、BaffleInstalled、ExhaustOK、GasReady、GasIdentityOK、EmergencyPurgePermitted、LiftReady、DriveReady、EquipmentAlarm、MeasurementsValid、RotorUp、RotorStopped、RecordBusy、RecordStored、RecordAlarm。DINT 输入：CycleMs、BatchId、RecordBatchId。REAL 输入：DepthMm、RotorRpm、GasLMin、MeltTempC。

DINT 输出：StateCode、FaultCode、GoodCount、RejectCount、RecordExposureMs、RequestedBatchId。BOOL 输出：Busy、CycleDone、Fault、LowerCmd、RaiseCmd、SpinPermit、RotorStopRequest、LiftHoldRequest、GasEnable、EmergencyPurgeRequest、RecordRequest、RecordAck、ProcessComplete、TransferPermit、Quarantine。REAL 输出：GasSetLMin、SpeedSetRpm。

SafetyOK 是外部独立保护系统许可；监督动作请求不等于执行器真实动作反馈。机械保持、独立联锁、驱动内部闭环及化学/热力过程的实体安全由外部系统承担。本任务只评价规定的接口轨迹，不表示现场安全认证。

## R02 工艺背景与设备分工

铝液炉次转子除气工艺旨在通过转子搅拌去除铝液中的氢气。流程包括：核对合金/配方、干燥预热转子和挡板，带气静止浸入，建立实测转速，在温度/气量/浸入/转速持续 600 秒的有效处理窗口内运行，随后带气停转，停转撤出，实测断气，最后进行同炉次新鲜记录确认及清除。异常时禁止自动继续或撤出，保持独立机构控制并请求经许可的应急吹扫；完成处理不等于含氢量合格。

## R03 初值、扫描语义与事件历史

新实例从阶段 0 开始，故障码和计数为零。公开 HMI 码固定为：核对 0、建立吹扫 10、下放浸入 20、建立转速 30、有效处理 40、等待停转 50、撤出 60、断气确认 70、记录启动 80、记录等待 85、记录清除 87、完成 90、锁存故障 999。91 为保留拒收码，本任务不得主动进入，RejectCount 保持零。

每次调用最多推进一个正常工序，所有动作和状态输出反映本次调用结束时的阶段。新进入工序的调用不计入该工序后续等待时间；从下一次调用累计 CycleMs。等待、完成和故障没有工序超时。内部变量名称、计时和边沿存储方式不属于公开接口。

工艺过程中需要记录关键事件以维持状态一致性，这些记录在特定事件发生时更新，其余扫描保持。只有 R07 的复位守卫满足且 ResetCmd 成立、人工复位被接受时，才将这些记录恢复为尚未发生或数值 0；未满足守卫的复位请求保持原事件历史。具体记录含义如下：
- 启动确认：接受周期时记住是否已启动。
- 吹扫建立：确认气体流量达标。
- 浸入确认：确认转子已浸入合格深度。
- 转速建立：确认转子达到合格转速。
- 处理完成：确认有效处理窗口已满。
- 停转确认：确认转子已静止。
- 撤出确认：确认转子已抬起。
- 断气确认：确认气体流量已切断。
- 记录启动：确认记录事务已启动。
- 记录确认：确认记录已落盘。
- 记录清除：确认记录握手已清除。
- 选定批次：接受周期时记住 BatchId。
- 暴露时间：记录有效处理窗口的实际持续时间。

## R04 新周期启动

只在阶段 0 接受新的 StartCmd 上升沿，同时要求 AutoMode、WorkpiecePresent、LadleLocated、LadleQualified、AlloyMatched、RecipeQualified、RotorDryPreheated、BaffleInstalled、ExhaustOK、GasReady、GasIdentityOK、MeasurementsValid 成立，BatchId 大于 0，RotorUp 为真，DepthMm 小于等于 5.0，RotorStopped 为真，RotorRpm 小于等于 1.0，GasLMin 小于等于 0.1，MeltTempC 在 700.0 到 740.0 之间（含边界），RecordBusy 和 RecordStored 均不成立。全局故障仍优先。未满足条件的启动不排队，持续按住不重复触发；在故障或恢复中按住的启动也必须释放后再按才能开始。接受启动时，记录“启动确认”为真，其他布尔记录为假，选定批次为当前 BatchId，暴露时间为 0。

## R05 工序流程与时限

**阶段 10：建立吹扫**
在合格排风和气体条件下，等待实测 GasLMin 在 8.0 到 12.0 之间（含边界）。满足后进入阶段 20，并记录“吹扫建立”为真。若等待达到或超过 5000 ms 且未满足条件，锁存故障码 110。

**阶段 20：下放浸入**
带气下放转子，等待 RotorUp 为假且 DepthMm 在 240.0 到 260.0 之间（含边界）。满足后进入阶段 30，并记录“浸入确认”为真。若等待达到或超过 5000 ms 且未满足条件，锁存故障码 120。

**阶段 30：建立转速**
浸入且供气正常后，等待 RotorStopped 为假且 RotorRpm 在 450.0 到 550.0 之间（含边界）。满足后进入阶段 40，并记录“转速建立”为真。若等待达到或超过 5000 ms 且未满足条件，锁存故障码 130。

**阶段 40：有效处理窗口**
连续保持实测温度、流量、浸入深度和转速。没有全局故障时，累计等待达到或超过 600000 ms 即进入 50，记录本周期处理完成，并将 RecordExposureMs 所代表的暴露时间记为该扫描实际累计值（可略大于 600000，不强制截断）。该正常规则先于 605000 ms 的后备超时 140；窗口失守先按 R06 立即故障，不以暂停或延长计时补足无效处理。

**阶段 50：等待停转**
保持浸入与供气，等待 RotorStopped 为真且 RotorRpm 小于等于 1.0。满足后进入阶段 60，并记录“停转确认”为真。若等待达到或超过 5000 ms 且未满足条件，锁存故障码 150。

**阶段 60：撤出**
静止带气撤出转子，等待 RotorUp 为真且 DepthMm 小于等于 5.0。满足后进入阶段 70，并记录“撤出确认”为真。若等待达到或超过 5000 ms 且未满足条件，锁存故障码 160。

**阶段 70：断气确认**
已撤出并停转后关闭气路，等待 GasLMin 小于等于 0.1。满足后进入阶段 80，并记录“断气确认”为真。若等待达到或超过 5000 ms 且未满足条件，锁存故障码 170。

**阶段 80：记录启动**
启动新鲜炉次处理记录事务，等待 RecordBusy 为真且 RecordStored 为假。满足后进入阶段 85，并记录“记录启动”为真。若等待达到或超过 5000 ms 且未满足条件，锁存故障码 180。

**阶段 85：记录等待**
等待同炉次记录落盘确认，即 RecordStored 为真、RecordBusy 为假且 RecordBatchId 等于选定批次。满足后进入阶段 87，并记录“记录确认”为真。若等待达到或超过 5000 ms 且未满足条件，锁存故障码 185。

**阶段 87：记录清除**
清除已完成记录握手，等待 RecordBusy 为假且 RecordStored 为假。满足后进入阶段 90，并记录“记录清除”为真。若等待达到或超过 5000 ms 且未满足条件，锁存故障码 187。

**阶段 90：完成**
处理操作完成，含氢量及夹杂物质量仍需独立检测。完成需 CycleAck 且 WorkpiecePresent 为假才回阶段 0；确认调用不同时接受新周期。GoodCount 只在进入完成时增加一次，持续完成不得重复增加。计数不因确认或故障复位清零。

## R06 全局诊断顺序

若调用开始时还未处于锁存故障，按调用开始时的阶段和当前采样输入依次检查，第一项成立即锁存，当前扫描不再正常推进：

1. SafetyOK 为假：1。
2. 周期工序执行中（阶段不属于 0、90）StopCmd 为真：2。
3. 周期工序执行中（阶段不属于 0、90）AutoMode 为假：3。
4. CycleMs 小于等于 0 或大于 100：4。
5. DepthMm 为 NaN 或正负无穷：900。
6. RotorRpm 为 NaN 或正负无穷：901。
7. GasLMin 为 NaN 或正负无穷：902。
8. MeltTempC 为 NaN 或正负无穷：903。
9. LiftReady 为假、DriveReady 为假、EquipmentAlarm 为真或 RecordAlarm 为真：5。
10. 矛盾反馈：(RotorUp 为真且 DepthMm 大于 5.0) 或 (RotorStopped 为真且 RotorRpm 大于 1.0) 或 (RecordBusy 为真且 RecordStored 为真)：6。
11. 批次身份或合格安装变更：阶段属于 10,20,30,40,50,60,70,80,85,87，且下列运行资格任一不满足或 BatchId 不等于本周期接受启动时记录的编号：7。运行资格为 WorkpiecePresent、LadleLocated、LadleQualified、AlloyMatched、RecipeQualified、RotorDryPreheated、BaffleInstalled、ExhaustOK、GasReady、GasIdentityOK、MeasurementsValid 全为真且 BatchId > 0。这里不重复启动时的转子上位、停转、断气或无记录事务条件；这些反馈按各自阶段诊断检查。
12. 合格气量丢失：阶段属于 20,30,40,50,60 且 GasLMin 不在 8.0 到 12.0 之间：8。
13. 浸入丢失：阶段属于 30,40,50 且 (RotorUp 为真 或 DepthMm 不在 240.0 到 260.0 之间)：9。
14. 熔体温度超出合格处理温度：阶段属于 10,20,30,40 且 MeltTempC 不在 700.0 到 740.0 之间：10。
15. 有效暴露速度丢失：阶段等于 40 且 (RotorStopped 为真 或 RotorRpm 不在 450.0 到 550.0 之间)：11。
16. 插入或撤出期间意外旋转：阶段属于 10,20,60,70,80,85,87 且 (RotorStopped 为假 或 RotorRpm 大于 1.0)：12。
17. 意外浸入转子：阶段属于 10,70,80,85,87 且 (RotorUp 为假 或 DepthMm 大于 5.0)：13。
18. 气体隔离丢失：阶段属于 80,85,87 且 GasLMin 大于 0.1：14。
19. 陈旧或非请求记录：阶段属于 10,20,30,40,50,60,70 且 (RecordBusy 为真 或 RecordStored 为真)：15。
20. 无新鲜忙碌握手的记录完成：阶段等于 80 且 RecordStored 为真：16。
21. 缺失或错误批次记录：阶段等于 85 且 (RecordBusy 为假且 RecordStored 为假 或 (RecordStored 为真且 RecordBatchId 不等于选定批次))：17。
22. 无效工程测量：DepthMm 小于 0.0 或大于 300.0，或 RotorRpm 小于 0.0 或大于 650.0，或 GasLMin 小于 0.0 或大于 20.0，或 MeltTempC 小于 600.0 或大于 800.0，或 BatchId 小于 0，或 RecordBatchId 小于 0：18。

## R07 故障保持与恢复

只在调用开始已经处于锁存故障时接受人工复位。ResetCmd 必须成立，并且以下条件必须全部按所列逻辑满足：（（SafetyOK成立，并且LiftReady成立，并且DriveReady成立，并且EquipmentAlarm不成立，并且RecordAlarm不成立，并且WorkpiecePresent不成立，并且RotorUp成立，并且DepthMm不大于5.0，并且RotorStopped成立，并且RotorRpm不大于1.0，并且GasLMin不大于0.1，并且RecordBusy不成立，并且RecordStored不成立），并且DepthMm为有限 binary32 数，并且RotorRpm为有限 binary32 数，并且GasLMin为有限 binary32 数，并且MeltTempC为有限 binary32 数）。满足时清除故障码，返回 核对炉次、合金配方、干燥预热转子及挡板；必须在转子已抬起且停转断气时启动（HMI 0）。不额外增加其他输入条件；条件不满足则保持原故障。

有效复位将本周期的事件历史恢复为尚未发生，本批计量值和进度记录恢复为零；累计 GoodCount、RejectCount 保留。本次恢复调用不再处理正常工序或新启动，启动沿仍被观察并消耗。后续非故障调用重新按全局诊断规则检查，非法周期或测量输入不因前次成功恢复而永久豁免。

## R08 动作与状态输出

StateCode 每扫描取当前工艺阶段码。Busy 只在阶段不属于 0、90、91、999 时为真。CycleDone 只在阶段属于 90、91 时为真。Fault 只在阶段等于 999 时为真。FaultCode 在无故障时为零。

LowerCmd 恰在阶段 20、R06 第 11 项列出的运行资格全部满足、RotorStopped 为真、RotorRpm ≤ 1.0、GasLMin 位于含端点区间 [8.0,12.0] 时为真。此命令不要求 RotorUp 为真或断气。

RaiseCmd 恰在阶段 60、R06 第 11 项的运行资格全部满足、RotorStopped 为真、RotorRpm ≤ 1.0、GasLMin 位于 [8.0,12.0] 时为真。

SpinPermit 恰在阶段 30 或 40、R06 第 11 项的运行资格全部满足、GasLMin 在 [8.0,12.0]、RotorUp 为假、DepthMm 在 [240.0,260.0]、MeltTempC 在 [700.0,740.0] 时为真；区间均含端点。它不要求 RotorStopped 或低速反馈。

RotorStopRequest 在阶段不属于 30、40 时为真。

LiftHoldRequest 在阶段不属于 20、60 时为真。

GasEnable 在阶段属于 10,20,30,40,50,60 时为真；或在阶段 999 且 DepthMm 大于 5.0、RotorUp 为假、EmergencyPurgePermitted、GasReady、GasIdentityOK、ExhaustOK 均为真时为真。

EmergencyPurgeRequest 仅在阶段 999 且 DepthMm 大于 5.0、RotorUp 为假、EmergencyPurgePermitted、GasReady、GasIdentityOK、ExhaustOK 均为真时为真。

GasSetLMin 在阶段属于 10,20,30,40,50,60 时为 10.0；在阶段 999 且满足应急吹扫条件时为 5.0；其余为 0.0。

SpeedSetRpm 在阶段属于 30、40 时为 500.0；其余为 0.0。

RecordRequest 仅在阶段 80 且 RecordBusy 为假、RecordStored 为假时为真。

RecordAck 仅在阶段 87 时为真。

RequestedBatchId 每扫描取选定批次。

RecordExposureMs 每扫描取暴露时间。

ProcessComplete 仅在阶段 90 时为真。

TransferPermit 仅在阶段 90 且 RotorUp 为真、DepthMm 小于等于 5.0、RotorStopped 为真、RotorRpm 小于等于 1.0、GasLMin 小于等于 0.1、RecordBusy 为假、RecordStored 为假时为真。

Quarantine 仅在阶段 999 且“启动确认”记录为真时为真。

## R09 数值与时间语义

REAL 使用 IEEE 754 binary32，按最近值、偶数舍入；包含 NaN、正负无穷、正负零及次正规数，不用 LREAL 或快速浮点替代。DINT 按有符号 32 位模运算。CycleMs 单位毫秒；其正常合法范围及非法时的诊断按 R06，故障恢复仅按 R07。持续工艺中，只有明确列出的等待上限才导致超时；没有终止反馈时不得给持续运行阶段添加额外总时限。外部反馈不假设必然最终到达。

## R98 扫描与边界的共同约定

新实例从等待阶段开始，故障码、累计计数和本批数值记录为零，本周期事件历史均为尚未发生。每个调用只使用一次采样输入。开始时已故障则只处理所列恢复条件；否则先按故障列表的先后顺序锁存第一个全局诊断，命中时不再正常推进。未发生全局故障才处理正常工艺，正常完成反馈或已规定的质量判定优先于同阶段等待超时；一调用最多接受一个工艺阶段规则。

各项时限在累计等待达到或超过门槛时成立，恰好相等也属于到期；不能把“超过”理解为必须再多等一个扫描。进入阶段的扫描不计入新阶段等待，从下一调用开始累加 CycleMs；没有阶段变化的事件确认不清等待时间。各阶段不得串用计时。所有输出在调用末尾按已接受事件和同一采样输入完整更新。

每个扫描都观察启动沿，包括故障和恢复扫描。未被接受的启动不排队，保持按下不能在恢复后自行开始。新故障不能在同一扫描被复位；完成交接和新启动也不能合并为同一调用。累计合格/拒收计数仅在相应完成阶段被新进入时加一，交接及人工复位不清零。REAL 阈值按 binary32 最近偶数舍入解释，DINT 运算遵循有符号32位模语义。
