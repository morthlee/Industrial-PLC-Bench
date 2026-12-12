## R01 交付与接口

编写 IEC 61131-3 ST 功能块 DUT。仅提交完整 ST，注释使用 (* ... *)，不包含 PROGRAM、CONFIGURATION、内联 C 或厂商专有语法。内部存储、阶段表示和控制结构自由，标识符不得与 IEC 类型或内置函数产生大小写不敏感重名。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、RecipeQualified、AlloyMatched、MoldQualified、StarterLocated、PitClear、PitLevelOK、LubricationOK、MeasurementsValid、ProtectionReady、ProtectionTrip、WaterCircuitPermitted、WaterLeak、BleedOut、DriveReady、MetalSupplyReady、FeedClosed、FeedStopped、DriveStopped、ShellEstablished、EndCastCmd、TailClear、NoLiquidMetal、CoolingReleasePermit、RecordStored、RecordAlarm。

DINT 输入：CycleMs、BatchId、RecordBatchId、MeasurementAgeMs。

REAL 输入：MoldLevelMm、PrimaryLmin、SecondaryLmin、CastSpeedMmMin、CastLengthMm、MeltTempC、SurfaceC、FeedLmin。

BOOL 输出：Busy、CycleDone、Fault、CoolingRequest、FeedEnable、FeedCloseRequest、WithdrawRequest、DriveStopRequest、IndependentProtectionRequest、EmergencyProfileRequest、HotHold、CastComplete、Quarantine、RecordRequest。

DINT 输出：StateCode、FaultCode、GoodCount、RejectCount、TrackedBatchId。

REAL 输出：LevelSetMm、SpeedSetMmMin。

## R02 设备分工与工艺背景

本任务模拟铝锭直接水冷半连续铸造单元。PLC 负责工艺协调、状态监督及请求/应答握手，独立保护系统负责安全联锁、机械保持及应急处置。SafetyOK 来自独立保护系统，本任务不实现安全控制器。冷却水建立、充型、下引、断料及尾部冷却由 PLC 协调，但实际执行依赖外部反馈。漏水和漏铝由独立应急处置控制，普通冷却请求不替代事故保护。本任务仅评价规定的接口轨迹，不表示现场安全认证。

## R03 初值、扫描语义与事件历史

新实例从等待阶段（StateCode 0）开始，故障码、GoodCount 和 RejectCount 为零。公开 HMI 状态码固定为：等待 0、冷却建立 10、充型 20、低速起铸 30、稳态调节 40、断料确认 50、撤下引并确认停机 55、持续冷却 60、已冷态释放后的断水及记录确认 70、完成 90、锁存故障 999。91 为保留拒收码，本任务不得主动进入，RejectCount 保持零。

每次调用最多推进一个正常工序，所有动作和状态输出反映本次调用结束时的阶段。新进入工序的调用不计入该工序后续等待时间；从下一次调用累计 CycleMs。等待、完成和故障没有工序超时。内部变量名称、计时和边沿存储方式不属于公开接口。

工艺过程中需记录以下关键事件历史，用于后续输出逻辑判断：
1. **启动确认**：接受新周期时置位，故障恢复时复位。
2. **冷却水确认**：在冷却建立阶段确认水流合格后置位。
3. **充型确认**：在充型阶段液位达标且壳资格成立时置位。
4. **壳资格确认**：在充型阶段液位达标且壳资格成立时置位。
5. **运行确认**：在低速起铸阶段速度及液位合格后置位。
6. **断料确认**：在断料确认阶段实际断料成立时置位。
7. **尾部清空确认**：在断料确认阶段实际断料成立时置位。
8. **冷态确认**：在持续冷却阶段表面温度达标且释放许可成立时置位。
9. **停止确认**：在持续冷却阶段表面温度达标且释放许可成立时置位。
10. **记录确认**：在已冷态释放后的断水及记录确认阶段记录存储成功且批次匹配时置位。
11. **选定批次**：接受新周期时记录当前 BatchId，故障恢复时复位为 0。

## R04 新周期启动

只在等待阶段接受新的 StartCmd 上升沿，同时要求 AutoMode、WorkpiecePresent、StarterLocated、RecipeQualified、AlloyMatched、MoldQualified、PitClear、PitLevelOK、LubricationOK、MeasurementsValid 成立，MeasurementAgeMs 在 0–500 ms（含边界），BatchId 大于 0，ProtectionReady 成立且 ProtectionTrip 不成立，WaterCircuitPermitted 成立且 WaterLeak、BleedOut 不成立，DriveReady 成立，MeltTempC 在 690.0–730.0 °C（含边界），MetalSupplyReady 成立，FeedClosed、FeedStopped 成立且 FeedLmin 小于等于 0.01，DriveStopped 成立，CastSpeedMmMin 小于等于 0.1，MoldLevelMm 小于等于 1.0，CastLengthMm 小于等于 1.0，RecordStored 和 RecordAlarm 均不成立。全局故障仍优先。未满足条件的启动不排队，持续按住不重复触发；在故障或恢复中按住的启动也必须释放后再按才能开始。接受启动时，记录“启动确认”为真，其余事件历史复位为假，“选定批次”记录当前 BatchId。

## R05 冷却建立与充型

接受周期后进入冷却建立阶段。仅当 PrimaryLmin 在 50.0–80.0 L/min（含边界）且 SecondaryLmin 在 100.0–140.0 L/min（含边界）时，确认冷却水建立，记录“冷却水确认”为真，进入充型阶段。若等待达到或超过 10000 ms 仍未满足，锁存故障码 110。

充型阶段，仅当 MoldLevelMm 在 58.0–65.0 mm（含边界）且 ShellEstablished 成立时，确认充型完成，记录“充型确认”和“壳资格确认”为真，进入低速起铸阶段。若等待达到或超过 40000 ms 仍未满足，锁存故障码 120。

## R06 低速起铸与稳态调节

低速起铸阶段，仅当 CastLengthMm 大于等于 20.0 mm，CastSpeedMmMin 在 55.0–65.0 mm/min（含边界），且 MoldLevelMm 在 45.0–75.0 mm（含边界）时，确认运行合格，记录“运行确认”为真，进入稳态调节阶段。若等待达到或超过 40000 ms 仍未满足，锁存故障码 130。

稳态调节阶段，当 CastLengthMm 大于等于 120.0 mm 或收到 EndCastCmd 时，进入断料确认阶段。若等待达到或超过 150000 ms 仍未满足，锁存故障码 140。

## R07 断料确认与撤下引并确认停机

断料确认阶段，仅当 FeedClosed、FeedStopped 成立，FeedLmin 小于等于 0.01，TailClear、NoLiquidMetal 成立，且 MoldLevelMm 小于等于 10.0 mm 时，确认实际断料，记录“断料确认”和“尾部清空确认”为真，进入撤下引并确认停机阶段。若等待达到或超过 90000 ms 仍未满足，锁存故障码 150。

撤下引并确认停机阶段，仅当 FeedClosed、FeedStopped 成立，FeedLmin 小于等于 0.01，DriveStopped 成立，且 CastSpeedMmMin 小于等于 0.1 mm/min 时，确认停止，进入持续冷却阶段。若等待达到或超过 1000 ms 仍未满足，锁存故障码 155。

## R08 持续冷却与冷态释放

持续冷却阶段，仅当 FeedClosed、FeedStopped 成立，FeedLmin 小于等于 0.01，DriveStopped 成立，CastSpeedMmMin 小于等于 0.1 mm/min，TailClear、NoLiquidMetal 成立，SurfaceC 小于等于 80.0 °C，且 CoolingReleasePermit 成立时，确认冷态释放，记录“冷态确认”和“停止确认”为真，进入已冷态释放后的断水及记录确认阶段。此阶段无超时限制。

已冷态释放后的断水及记录确认阶段，仅当 PrimaryLmin 小于等于 0.1 L/min，SecondaryLmin 小于等于 0.1 L/min，RecordStored 成立，且 RecordBatchId 等于“选定批次”时，确认记录完成，记录“记录确认”为真，进入完成阶段。若等待达到或超过 15000 ms 仍未满足，锁存故障码 170。

## R09 完成交接

完成阶段需 CycleAck 且 WorkpiecePresent 为假才回等待；确认调用不同时接受新周期。GoodCount 只在进入完成阶段时增加一次，持续完成不得重复增加。计数不因确认或故障复位清零。

## R10 工艺指令与输出

LevelSetMm 始终为 60.0 mm。SpeedSetMmMin 在稳态调节阶段为 90.0 mm/min，其余阶段为 60.0 mm/min。

CoolingRequest 仅在冷却建立、充型、低速起铸、稳态调节、断料确认、撤下引并确认停机、持续冷却阶段，且 WaterCircuitPermitted 成立、WaterLeak 和 BleedOut 不成立时为真。

下述两个输出共用当前资格条件：RecipeQualified、AlloyMatched、MoldQualified、PitClear、PitLevelOK、LubricationOK、MeasurementsValid、ProtectionReady、WaterCircuitPermitted、DriveReady 为真，ProtectionTrip、WaterLeak、BleedOut 为假，MeasurementAgeMs 在 [0,500] 且 BatchId > 0；PrimaryLmin 在 [50,80]、SecondaryLmin 在 [100,140]，均含端点。FeedEnable 恰在充型、低速起铸、稳态调节阶段，且本周期冷却水已确认、上述共用条件成立、MetalSupplyReady 为真、MeltTempC 在 [690,730] 时为真。它不额外要求启动时的停机、关料、空模、StarterLocated 或新 StartCmd 条件。FeedCloseRequest 每扫描为 FeedEnable 的逻辑反。

WithdrawRequest 恰在低速起铸、稳态调节、断料确认阶段，且本周期充型与壳资格已确认、上述共用条件和 ShellEstablished 成立时为真；此输出不额外要求 MetalSupplyReady、MeltTempC 窗口或启动时停机/空模条件。断料确认 50 期间仍可保持受控尾段下引；进入 55 后撤销下引并等实际停机。DriveStopRequest 每扫描为 WithdrawRequest 的逻辑反。

IndependentProtectionRequest 仅在锁存故障时为真。EmergencyProfileRequest 仅在锁存故障且“启动确认”为真时为真。HotHold 仅在持续冷却阶段为真。CastComplete 仅在完成阶段且“记录确认”为真时为真。Quarantine 仅在锁存故障且“启动确认”为真时为真。RecordRequest 仅在已冷态释放后的断水及记录确认阶段，且“冷态确认”、“停止确认”为真时为真。

TrackedBatchId 始终输出“选定批次”的值。

## R11 全局诊断顺序

若调用开始时还未处于锁存故障，按调用开始时的阶段和当前采样输入依次检查，第一项成立即锁存，当前扫描不再正常推进：

1. SafetyOK 为假：1。
2. 周期工序执行中 StopCmd 为真：2；等待或完成不触发此项。
3. 周期工序执行中 AutoMode 为假：3；等待或完成不触发此项。
4. CycleMs 小于等于 0 或大于 100 ms：4。
5. MoldLevelMm 为 NaN 或正负无穷：900。
6. PrimaryLmin 为 NaN 或正负无穷：901。
7. SecondaryLmin 为 NaN 或正负无穷：902。
8. CastSpeedMmMin 为 NaN 或正负无穷：903。
9. CastLengthMm 为 NaN 或正负无穷：904。
10. MeltTempC 为 NaN 或正负无穷：905。
11. SurfaceC 为 NaN 或正负无穷：906。
12. FeedLmin 为 NaN 或正负无穷：907。
13. 在冷却建立至已冷态释放后的断水及记录确认阶段（10-70），工艺身份或测量无效：5。具体为：RecipeQualified、AlloyMatched、MoldQualified、PitClear、PitLevelOK、LubricationOK、MeasurementsValid 任一不成立，或 MeasurementAgeMs 不在 0–500 ms，或 BatchId 小于等于 0，或 BatchId 不等于“选定批次”。
14. 在冷却建立至已冷态释放后的断水及记录确认阶段（10-70），独立保护/水流/驱动条件丢失：6。具体为：ProtectionReady 不成立，或 ProtectionTrip 成立，或 WaterCircuitPermitted 不成立，或 WaterLeak 成立，或 BleedOut 成立，或 DriveReady 不成立。
15. 在充型至持续冷却阶段（20-60），实际冷却超出合格窗口：7。具体为：PrimaryLmin 不在 50.0–80.0 L/min，或 SecondaryLmin 不在 100.0–140.0 L/min。
16. 在充型至稳态调节阶段（20-40），供料服务或熔体温度丢失：8。具体为：MetalSupplyReady 不成立，或 MeltTempC 不在 690.0–730.0 °C。
17. 在充型至稳态调节阶段（20-40），模具液位过高：9。具体为：MoldLevelMm 大于 75.0 mm。
18. 在低速起铸至稳态调节阶段（30-40），模具液位过低或壳资格丢失：10。具体为：MoldLevelMm 小于 45.0 mm，或 ShellEstablished 不成立。
19. 在低速起铸至断料确认阶段（30-50），下引超速：11。具体为：CastSpeedMmMin 大于 100.0 mm/min。
20. 在低速起铸至断料确认阶段（30-50），支撑行程极限：12。具体为：CastLengthMm 大于 220.0 mm。
21. 在断料确认阶段（50），等待达到或超过 1000 ms 且供料未关闭：13。具体为：FeedClosed 不成立，或 FeedStopped 不成立，或 FeedLmin 大于 0.01。
22. 在持续冷却阶段（60），实际停止丢失：14。具体为：FeedClosed 不成立，或 FeedStopped 不成立，或 FeedLmin 大于 0.01，或 DriveStopped 不成立，或 CastSpeedMmMin 大于 0.1。
23. 在撤下引并确认停机至持续冷却阶段（55-60），尾部或残留液体证据丢失：17。具体为：TailClear 不成立，或 NoLiquidMetal 不成立。
24. 在已冷态释放后的断水及记录确认阶段（70），冷态释放证据丢失：15。具体为：FeedClosed 不成立，或 FeedStopped 不成立，或 FeedLmin 大于 0.01，或 DriveStopped 不成立，或 CastSpeedMmMin 大于 0.1，或 TailClear 不成立，或 NoLiquidMetal 不成立，或 SurfaceC 大于 80.0 °C，或 CoolingReleasePermit 不成立。
25. 在已冷态释放后的断水及记录确认阶段（70），记录失败或批次错误：16。具体为：RecordAlarm 成立，或 RecordStored 成立但 RecordBatchId 不等于“选定批次”。

## R12 故障保持

保持首个 FaultCode，后续诊断不覆盖。故障中 IndependentProtectionRequest、FeedCloseRequest、DriveStopRequest 为真；CoolingRequest、FeedEnable、WithdrawRequest、RecordRequest、HotHold、CastComplete 为假。若本周期已接受启动，则 EmergencyProfileRequest 和 Quarantine 为真，否则为假。LevelSetMm 保持 60.0，SpeedSetMmMin 保持 60.0。普通工艺请求退出后由独立保护系统处理事故，不自动复铸。新故障即使与 ResetCmd 同扫描到达也不能立即清除。

## R13 外部恢复

只在调用开始已经处于锁存故障时接受人工复位。ResetCmd 必须成立，并且以下条件必须全部按所列逻辑满足：（（SafetyOK成立，并且ProtectionReady成立，并且ProtectionTrip不成立，并且WaterLeak不成立，并且BleedOut不成立，并且FeedClosed成立，并且FeedStopped成立，并且FeedLmin不大于0.01，并且DriveStopped成立，并且CastSpeedMmMin不大于0.1，并且NoLiquidMetal成立，并且SurfaceC不大于80.0，并且CoolingReleasePermit成立，并且WorkpiecePresent不成立），并且MoldLevelMm为有限 binary32 数，并且PrimaryLmin为有限 binary32 数，并且SecondaryLmin为有限 binary32 数，并且CastSpeedMmMin为有限 binary32 数，并且CastLengthMm为有限 binary32 数，并且MeltTempC为有限 binary32 数，并且SurfaceC为有限 binary32 数，并且FeedLmin为有限 binary32 数）。满足时清除故障码，返回 合格模具与底座就位，先确认关料停机和铸坑资格（HMI 0）。不额外增加其他输入条件；条件不满足则保持原故障。

有效复位将本周期的事件历史恢复为尚未发生，本批计量值和进度记录恢复为零；累计 GoodCount、RejectCount 保留。本次恢复调用不再处理正常工序或新启动，启动沿仍被观察并消耗。后续非故障调用重新按全局诊断规则检查，非法周期或测量输入不因前次成功恢复而永久豁免。

## R14 状态、数值和互锁约定

Busy 只表示上述周期工序（10-70）；CycleDone 只在完成（90）；Fault 只在锁存故障（999）；FaultCode 在无故障时为零。StateCode、计数及全部输出每次完整更新。

REAL 使用 IEEE 754 binary32，按最近值、偶数舍入；包含 NaN、正负无穷、正负零及次正规数，不用 LREAL 或快速浮点替代。DINT 按有符号 32 位模运算。冷却请求必须有水流许可且无泄漏；供料使能必须有冷却水确认及工艺资格；下引请求必须有充型及壳资格确认；停止请求必须有下引请求的反相逻辑。

## R98 扫描与边界的共同约定

新实例从等待阶段开始，故障码、累计计数和本批数值记录为零，本周期事件历史均为尚未发生。每个调用只使用一次采样输入。开始时已故障则只处理所列恢复条件；否则先按故障列表的先后顺序锁存第一个全局诊断，命中时不再正常推进。未发生全局故障才处理正常工艺，正常完成反馈或已规定的质量判定优先于同阶段等待超时；一调用最多接受一个工艺阶段规则。

各项时限在累计等待达到或超过门槛时成立，恰好相等也属于到期；不能把“超过”理解为必须再多等一个扫描。进入阶段的扫描不计入新阶段等待，从下一调用开始累加 CycleMs；没有阶段变化的事件确认不清等待时间。各阶段不得串用计时。所有输出在调用末尾按已接受事件和同一采样输入完整更新。

每个扫描都观察启动沿，包括故障和恢复扫描。未被接受的启动不排队，保持按下不能在恢复后自行开始。新故障不能在同一扫描被复位；完成交接和新启动也不能合并为同一调用。累计合格/拒收计数仅在相应完成阶段被新进入时加一，交接及人工复位不清零。REAL 阈值按 binary32 最近偶数舍入解释，DINT 运算遵循有符号32位模语义。
