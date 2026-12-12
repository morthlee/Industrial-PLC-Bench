## R01 交付与接口

编写 IEC 61131-3 ST 功能块 DUT，辅助 FB 在 DUT 前声明。仅提交完整 ST，注释使用 (* ... *)，不包含 PROGRAM、CONFIGURATION、内联 C 或厂商专有语法。内部存储和控制结构可自行选择，标识符不得与 IEC 类型、内置函数产生大小写不敏感重名。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、BilletLocated、RecipeQualified、RecipeRevisionMatches、TrackingValid、MeasurementsValid、ThermalEstimateQualified、PyrometerQualified、BMSReady、BMSAlarm、CombustionAirOK、FurnacePressureOK、CoolingAvailable、HeatingPermitted、ThermalHoldPermitted、DoorsClosed、RollingLineReady、MillStandstill、DischargeCmd、TransferReady、DischargeDoorPermit、TransferComplete、OutfeedOccupied、TransferStopped、QualityGatesOK。

DINT 输入：CycleMs、BilletId、OutfeedBilletId、EstimateAgeMs、PyroAgeMs。

REAL 输入：Zone1C、Zone2C、SurfaceC、CoreEstimateC、DischargePyroC。

DINT 输出：StateCode、FaultCode、GoodCount、RejectCount、TrackedBilletId。

BOOL 输出：Busy、CycleDone、Fault、HeatEnableRequest、ThermalHoldRequest、BMSTripRequest、DischargePermit、TransferRequest、TransferStopRequest、ReheatRequired、SoakComplete、ProductionHold、BilletReleased、Quarantine、CoolingRetainRequest。

REAL 输出：Zone1SetC、Zone2SetC。

## R02 设备分工与工艺背景

本任务描述热装钢坯在均热炉中的加热、保温及出炉放行过程。PLC 负责工艺状态机、温度窗口判定、出炉许可及与独立出炉机构的握手。燃烧保护系统（BMS）和独立安全系统负责物理执行与保护，PLC 仅发出请求信号（如 HeatEnableRequest, BMSTripRequest），不直接控制燃烧器或切断阀。SafetyOK 来自独立保护系统，本任务不实现安全控制器。机械保持、独立联锁及驱动内部闭环由外部系统承担。本任务只评价规定的接口轨迹，不表示现场安全认证。

## R03 初值与扫描语义

新实例从等待阶段（StateCode 0）开始，故障码和计数为零。公开 HMI 码固定为：等待 0、加热/均热窗口建立 10、连续均热保持 20、轧线待机保温 30、出炉放行 40、完成 90、锁存故障 999。91 为保留拒收码，本任务不得主动进入，RejectCount 保持零。

每次调用最多推进一个正常工序，所有动作和状态输出反映本次调用结束时的阶段。新进入工序的调用不计入该工序后续等待时间；从下一次调用累计 CycleMs。等待、完成和故障没有工序超时。内部变量名称、计时和边沿存储方式不属于公开接口。

## R04 新周期启动

只在等待阶段（StateCode 0）接受新的 StartCmd 上升沿，同时要求 AutoMode、WorkpiecePresent、BilletLocated、RecipeQualified、RecipeRevisionMatches、TrackingValid、MeasurementsValid、ThermalEstimateQualified、PyrometerQualified、BilletId > 0、BMSReady、非 BMSAlarm、CombustionAirOK、FurnacePressureOK、CoolingAvailable、EstimateAgeMs 在 0-1000 ms 之间、PyroAgeMs 在 0-500 ms 之间、HeatingPermitted、ThermalHoldPermitted、DoorsClosed、TransferStopped、非 TransferComplete、非 OutfeedOccupied、SurfaceC >= 1050.0、CoreEstimateC >= 1000.0、Zone1C >= 1100.0、Zone2C >= 1100.0 成立。全局故障仍优先。未满足条件的启动不排队，持续按住不重复触发；在故障或恢复中按住的启动也必须释放后再按才能开始。

接受启动时，记录当前 BilletId 为追踪 ID（TrackedBilletId），并标记“已启动”历史状态。同时清除“均热窗口已见”、“均热合格”、“放行已授权”、“转移已见”等历史标记。

## R05 加热与均热窗口建立

进入阶段 10 后，PLC 下发两区设定值。当 Zone1C 在 1160.0-1220.0 之间、Zone2C 在 1150.0-1210.0 之间、SurfaceC 在 1160.0-1220.0 之间、CoreEstimateC 在 1150.0-1210.0 之间，且温差 (SurfaceC - CoreEstimateC) 在 -15.0 到 30.0 之间时，视为均热窗口建立，进入阶段 20，并标记“均热窗口已见”。

若阶段 10 累计等待时间达到或超过 180000 ms，锁存故障码 110。

## R06 连续均热保持

阶段 20 必须连续满足 R05 的所有温度和温差窗口。任一扫描失守时，先按 R11 全局诊断顺序处理：若无更早成立项，当扫描锁存故障码 10，不暂停计时、不留在 20 等待温度恢复。

在全局诊断均未触发的扫描，阶段累计时间达到或超过 30000 ms 即进入 30，记录本周期均热合格。正常转换先于 31000 ms 的后备超时 120；正常可达执行中先到达 30000 ms 转换，不能把 31000 ms 解释为额外温窗恢复宽限。

## R07 轧线待机保温与重新加热

阶段 30 为轧线待机保温。若当前温度窗口不再满足 R05 中的均热窗口条件（Zone1C/Zone2C/SurfaceC/CoreEstimateC/温差），则回退到阶段 10，并清除“均热窗口已见”、“均热合格”、“放行已授权”标记。

若满足出炉放行条件（DischargeCmd、RollingLineReady、非 MillStandstill、TransferReady、DischargeDoorPermit、温度窗口满足、DischargePyroC 在 1160.0-1220.0 之间、EstimateAgeMs/PyroAgeMs 有效、QualityGatesOK），进入阶段 40，并标记“放行已授权”。

## R08 出炉放行与交接

阶段 40 交独立出炉机构执行。若 TransferComplete、TransferStopped、OutfeedOccupied、OutfeedBilletId 等于追踪 ID、非 BilletLocated，则进入阶段 90，并标记“转移已见”。

若阶段 40 累计等待时间达到或超过 15000 ms，锁存故障码 140。

## R09 完成与计数

阶段 90 记录该钢坯出炉。完成需 CycleAck 且 WorkpiecePresent 为假才回等待。GoodCount 只在进入完成阶段 90 时增加一次，持续完成不得重复增加。计数不因确认或故障复位清零。

## R10 工艺指令与输出

下列条件组均使用当前采样输入：

- 身份及测量资格：RecipeQualified、RecipeRevisionMatches、TrackingValid、MeasurementsValid、ThermalEstimateQualified、PyrometerQualified 全为真，且 BilletId > 0。
- 炉体服务：BMSReady、CombustionAirOK、FurnacePressureOK、CoolingAvailable 全为真，BMSAlarm 为假。
- 数据新鲜度：EstimateAgeMs 在 [0,1000]、PyroAgeMs 在 [0,500]，均含端点。
- 转移窗口：RollingLineReady、TransferReady、DischargeDoorPermit、QualityGatesOK 全为真，MillStandstill 为假；R05 的完整温度及温差窗口成立，DischargePyroC 在 [1160,1220]，且满足上述数据新鲜度。

Zone1SetC 在阶段 10、20 为 1200.0，其他阶段均为 1170.0；Zone2SetC 在 10、20 为 1180.0，其他阶段均为 1170.0，包括等待、完成和故障。TrackedBilletId 输出最近一次接受启动时记录的 BilletId，新实例或有效复位后为零。

HeatEnableRequest 恰在阶段 10、20 且身份及测量资格、炉体服务、数据新鲜度、HeatingPermitted、DoorsClosed 均满足时为真。ThermalHoldRequest 恰在阶段 30 且上述三个条件组、ThermalHoldPermitted、DoorsClosed 均满足时为真。BMSTripRequest 恰在 999 为真。

DischargePermit 恰在阶段 30、本周期均热已合格，且身份及测量资格、炉体服务、转移窗口全部满足时为真；此许可不要求 DischargeCmd，DischargeCmd 只用于 R07 启动转移。ProductionHold 每扫描为 DischargePermit 的逻辑反，等待、加热、转移、完成、故障时也为真。

TransferRequest 恰在阶段 40、本周期已授权放行，且身份及测量资格、炉体服务、转移窗口全部满足、TransferComplete 为假时为真。TransferStopRequest 在非 40 时恒真；在 40 时仅在转移窗口不满足时为真。这两个输出各按本段条件求值，不额外添加或删除条件。

ReheatRequired 恰在 10 为真。SoakComplete 在本周期均热已合格且阶段为 30、40、90 时为真。BilletReleased 在阶段 90 且本周期已见一致的实际转移完成记录时为真。Quarantine 在 999 且本周期已接受启动时为真。CoolingRetainRequest 在本周期已接受启动、CoolingAvailable 为真且阶段为 10、20、30、40、999 时为真。所有未满足上述条件的对应 BOOL 输出为假。

## R11 全局诊断顺序

若调用开始时还未处于锁存故障，按调用开始时的阶段和当前采样输入依次检查，第一项成立即锁存，当前扫描不再正常推进：

1. SafetyOK 为假：1。
2. 周期工序执行中（阶段不属于 0、90）StopCmd 为真：2。
3. 周期工序执行中（阶段不属于 0、90）AutoMode 为假：3。
4. CycleMs 不在 1–100 ms（含边界）：4。
5. Zone1C 为 NaN 或正负无穷：900。
6. Zone2C 为 NaN 或正负无穷：901。
7. SurfaceC 为 NaN 或正负无穷：902。
8. CoreEstimateC 为 NaN 或正负无穷：903。
9. DischargePyroC 为 NaN 或正负无穷：904。
10. 阶段 10、20、30、40 期间，R10 的身份及测量资格或数据新鲜度不满足，或 BilletId 不等于追踪 ID：5。
11. 阶段 10、20、30、40 期间，R10 的炉体服务条件不满足：6。
12. 阶段 10、20、30 期间，DoorsClosed 为假：7。
13. 阶段 10、20 期间 HeatingPermitted 为假，或阶段 30 期间 ThermalHoldPermitted 为假：8。
14. 阶段 10、20、30、40 期间，Zone1C > 1250.0 或 Zone2C > 1250.0 或 SurfaceC > 1230.0 或 CoreEstimateC > 1220.0：9。
15. 阶段 20 期间，温度窗口不满足：10。
16. 阶段 40 期间，R10 定义的转移窗口不满足：11。
17. 阶段 10、20、30 期间，BilletLocated 为假：12。
18. 阶段 40 期间，TransferComplete 为真但 OutfeedOccupied 为假、OutfeedBilletId 不等于追踪 ID、BilletLocated 为真或 TransferStopped 为假：13。

## R12 故障保持与恢复

只在调用开始已经处于锁存故障时接受人工复位。ResetCmd 必须成立，并且以下条件必须全部按所列逻辑满足：（（SafetyOK成立，并且BMSReady成立，并且BMSAlarm不成立，并且CombustionAirOK成立，并且FurnacePressureOK成立，并且CoolingAvailable成立，并且TransferStopped成立，并且WorkpiecePresent不成立，并且BilletLocated不成立），并且Zone1C为有限 binary32 数，并且Zone2C为有限 binary32 数，并且SurfaceC为有限 binary32 数，并且CoreEstimateC为有限 binary32 数，并且DischargePyroC为有限 binary32 数）。满足时清除故障码，返回 热装钢坯已定位、炉体已处于合格热态；不在此启动冷炉或点火（HMI 0）。不额外增加其他输入条件；条件不满足则保持原故障。

有效复位将本周期的事件历史恢复为尚未发生，本批计量值和进度记录恢复为零；累计 GoodCount、RejectCount 保留。本次恢复调用不再处理正常工序或新启动，启动沿仍被观察并消耗。后续非故障调用重新按全局诊断规则检查，非法周期或测量输入不因前次成功恢复而永久豁免。

## R13 状态、数值和互锁约定

Busy 只表示阶段 10、20、30、40；CycleDone 只在阶段 90、91；Fault 只在阶段 999；FaultCode 在无故障时为零。StateCode、计数及全部输出每次完整更新。

REAL 使用 IEEE 754 binary32，按最近值、偶数舍入；包含 NaN、正负无穷、正负零及次正规数，不用 LREAL 或快速浮点替代。DINT 按有符号 32 位模运算。

## R98 扫描与边界的共同约定

新实例从等待阶段开始，故障码、累计计数和本批数值记录为零，本周期事件历史均为尚未发生。每个调用只使用一次采样输入。开始时已故障则只处理所列恢复条件；否则先按故障列表的先后顺序锁存第一个全局诊断，命中时不再正常推进。未发生全局故障才处理正常工艺，正常完成反馈或已规定的质量判定优先于同阶段等待超时；一调用最多接受一个工艺阶段规则。

各项时限在累计等待达到或超过门槛时成立，恰好相等也属于到期；不能把“超过”理解为必须再多等一个扫描。进入阶段的扫描不计入新阶段等待，从下一调用开始累加 CycleMs；没有阶段变化的事件确认不清等待时间。各阶段不得串用计时。所有输出在调用末尾按已接受事件和同一采样输入完整更新。

每个扫描都观察启动沿，包括故障和恢复扫描。未被接受的启动不排队，保持按下不能在恢复后自行开始。新故障不能在同一扫描被复位；完成交接和新启动也不能合并为同一调用。累计合格/拒收计数仅在相应完成阶段被新进入时加一，交接及人工复位不清零。REAL 阈值按 binary32 最近偶数舍入解释，DINT 运算遵循有符号32位模语义。
