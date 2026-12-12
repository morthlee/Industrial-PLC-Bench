## R01 交付与接口

编写 IEC 61131-3 ST 功能块 DUT，辅助 FB 在 DUT 前声明。只提交完整 ST，注释使用 (* ... *)，不包含 PROGRAM、CONFIGURATION、内联 C 或厂家专有语法。内部存储和控制结构可自行选择，标识符不得与 IEC 类型、内置函数产生大小写不敏感重名。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、CathodesQualified、AnodesQualified、SpacingQualified、RecipeQualified、MeasurementsValid、ChemistryQualified、AcidMistCaptureOK、PumpReady、PumpRunning、PumpAlarm、RecirculationPermitted、ContainmentOK、RectifierReady、RectifierCoolingOK、RampConfigured、RectifierAlarm、GroundProtectionOK、ShortCircuitAlarm、RectifierOff、DCIsolated、IndependentNoEnergy、EndCampaign、PostCirculationRelease。

DINT 输入：CycleMs（单位 ms）、CampaignId。

REAL 输入：FlowLMin、LevelMm、TemperatureC、CopperGL、AcidGL、CurrentA、CellVoltageV。

DINT 输出：StateCode、FaultCode、GoodCount、RejectCount、RequestedCampaignId。

BOOL 输出：Busy、CycleDone、Fault、CirculationCmd、RectifierEnable、RectifierTripRequest、ProductionPermit、ProductionHold、PostCirculation、ShutdownVerified、CampaignComplete、Quarantine。

REAL 输出：CurrentSetA、RampSetAperS。

## R02 设备分工与工艺背景

本任务模拟铜电积槽的循环、整流分级升降流及隔离后循环过程。工艺流程为：确认阴阳极/槽液/抽雾及电气隔离合格 -> 建立实际循环流量 -> 按 200/600/1000A 实测升流平台 -> 连续电积 -> 正常降流至零 -> 整流停机与直流隔离 -> 许可前持续后循环 -> 停泵断流。

PLC 负责工艺逻辑监督、请求/应答握手及状态输出。独立保护系统负责 SafetyOK 信号；机械保持、独立联锁、驱动内部闭环及化学/热力过程的实体安全由外部系统承担。本任务不实现安全控制器，不自动加酸、换极或宣称阴极质量合格。故障时请求独立电气跳闸，仅在围堰/液位/设备和循环权限合格时保留循环。

## R03 初值与扫描语义

新实例从等待阶段（StateCode 0）开始，故障码和计数为零。公开 HMI 码固定为：等待 0、建立流量 10、升流至 200A 20、升流至 600A 25、升流至 1000A 30、电积运行 40、降流 50、停机隔离 55、后循环 60、停泵 70、完成 90、锁存故障 999。91 为保留拒收码，本任务不得主动进入，RejectCount 保持零。

每次调用最多推进一个正常工序，所有动作和状态输出反映本次调用结束时的阶段。新进入工序的调用不计入该工序后续等待时间；从下一次调用累计 CycleMs。等待、完成和故障没有工序超时。内部变量名称、计时和边沿存储方式不属于公开接口。

## R04 新周期启动

只在等待阶段接受新的 StartCmd 上升沿，同时要求 AutoMode、WorkpiecePresent、CathodesQualified、AnodesQualified、SpacingQualified、RecipeQualified、MeasurementsValid、ChemistryQualified、AcidMistCaptureOK、ContainmentOK 成立，CampaignId 大于 0，LevelMm 在 800.0–1100.0 mm（含边界），TemperatureC 在 45.0–55.0 °C（含边界），CopperGL 在 35.0–50.0 g/L（含边界），AcidGL 在 140.0–200.0 g/L（含边界），RectifierReady、RectifierCoolingOK、RampConfigured、GroundProtectionOK 成立，RectifierAlarm、ShortCircuitAlarm 不成立，CurrentA 小于等于 1.0 A，RectifierOff、DCIsolated、IndependentNoEnergy 成立，CellVoltageV 小于等于 0.1 V，PumpReady、RecirculationPermitted 成立，PumpAlarm、PumpRunning 不成立，FlowLMin 小于等于 0.1 L/min，EndCampaign 不成立。全局故障仍优先。未满足条件的启动不排队，持续按住不重复触发；在故障或恢复中按住的启动也必须释放后再按才能开始。

接受启动时，记住本周期已接受启动，记录当前 CampaignId 为本周期编号，并将其余工艺事件历史标志（流量建立、低/中/高电流确认、结束请求、零电流确认、隔离确认、释放确认、泵停确认）为不成立。

## R05 建立循环流量

进入建立流量阶段后，请求循环。只有当 PumpReady 为真、PumpAlarm 为假、RecirculationPermitted 为真、PumpRunning 为真，且 FlowLMin 在 40.0–60.0 L/min（含边界）时，才确认流量建立并进入升流至 200A 阶段。若等待时间达到或超过 5000 ms 仍未建立流量，锁存故障码 110。

## R06 分级升流与电积运行

升流至 200A 阶段：CurrentSetA 设为 200.0 A。当 CurrentA 在 190.0–210.0 A（含边界），且 RectifierOff、DCIsolated 不成立时，确认低电流平台并进入升流至 600A 阶段。超时 15000 ms 锁存故障码 120。

升流至 600A 阶段：CurrentSetA 设为 600.0 A。当 CurrentA 在 570.0–630.0 A（含边界），且 RectifierOff、DCIsolated 不成立时，确认中电流平台并进入升流至 1000A 阶段。超时 15000 ms 锁存故障码 125。

升流至 1000A 阶段：CurrentSetA 设为 1000.0 A。当 CurrentA 在 950.0–1050.0 A（含边界），CellVoltageV 在 1.5–3.5 V（含边界），且 RectifierOff、DCIsolated 不成立时，确认运行窗口并进入电积运行阶段。超时 15000 ms 锁存故障码 130。

电积运行阶段：CurrentSetA 保持 1000.0 A。此阶段持续运行，无固定超时。若 EndCampaign 为真，记录结束请求并进入降流阶段。

## R07 降流与停机隔离

降流阶段：CurrentSetA 设为 0.0 A。当 CurrentA 小于等于 1.0 A 时，确认零电流并进入停机隔离阶段。超时 30000 ms 锁存故障码 150。

停机隔离阶段：当 CurrentA 小于等于 1.0 A，RectifierOff、DCIsolated、IndependentNoEnergy 成立，且 CellVoltageV 小于等于 0.1 V 时，确认隔离并进入后循环阶段。超时 5000 ms 锁存故障码 155。

## R08 后循环与停泵

后循环阶段：PostCirculation 输出为真。只有当 PostCirculationRelease 为真，且 TemperatureC 小于等于 52.0 °C 时，才允许停泵并进入停泵阶段。此阶段无固定超时，但受全局诊断约束。

停泵阶段：当 PumpRunning 不成立，且 FlowLMin 小于等于 0.1 L/min 时，确认泵停并进入完成阶段。超时 5000 ms 锁存故障码 170。

## R09 完成交接

完成阶段：GoodCount 只在进入完成时增加一次，持续完成不得重复增加。完成需 CycleAck 且 WorkpiecePresent 为假才回等待；确认调用不同时接受新周期。计数不因确认或故障复位清零。

## R10 工艺指令与输出

RampSetAperS 始终为 50.0 A/s。

CurrentSetA 在升流至 200A 阶段为 200.0，升流至 600A 阶段为 600.0，升流至 1000A 及电积运行阶段为 1000.0，其余阶段为 0.0。

CirculationCmd 在建立流量、升流至 200A、升流至 600A、升流至 1000A、电积运行、降流、停机隔离、后循环阶段为真。在锁存故障阶段，若本周期已经接受启动（不要求实际流量曾建立），且 RecirculationPermitted、ContainmentOK、MeasurementsValid 均成立，且 LevelMm 在 800.0–1100.0 mm、PumpReady 成立、PumpAlarm 不成立，则保持为真，否则为假。

RectifierEnable 仅在升流至 200A、升流至 600A、升流至 1000A、电积运行、降流阶段，且所有工艺资格（阴阳极/间距/配方/测量/化学/抽雾/围堰）、CampaignId 大于 0、液位/温度/铜/酸窗口、泵运行/流量窗口、整流器就绪/冷却/斜率/接地/无报警均成立时为真。

RectifierTripRequest 仅在锁存故障时为真。

ProductionPermit 仅在电积运行阶段，且所有工艺资格、液位/温度/铜/酸窗口、泵运行/流量窗口、整流器就绪/冷却/斜率/接地/无报警、CurrentA 在 950.0–1050.0 A、CellVoltageV 在 1.5–3.5 V、RectifierOff/DCIsolated 不成立、EndCampaign 不成立时为真。

ProductionHold 为 ProductionPermit 的逻辑非，即只要不满足 ProductionPermit 的任一条件，ProductionHold 即为真。

PostCirculation 仅在后循环阶段为真。

ShutdownVerified 在完成阶段，且 CurrentA 小于等于 1.0 A、RectifierOff、DCIsolated、IndependentNoEnergy 成立、CellVoltageV 小于等于 0.1 V、PumpRunning 不成立、FlowLMin 小于等于 0.1 L/min 时为真。

CampaignComplete 仅在完成阶段为真。

Quarantine 恰在锁存故障阶段且本周期已接受启动时为真；例如启动泵一直未建立流量、随后超时，仍保留本周期已启动的隔离历史。当前流量不能替代该历史，有效复位将其清除。

RequestedCampaignId 始终输出启动时记录的选定批次号。

## R11 工序时限

建立流量、升流至 200A、升流至 600A、升流至 1000A、降流、停机隔离、停泵各允许等待 5000 ms（升流阶段为 15000 ms，降流为 30000 ms），超时代码依次为 110、120、125、130、150、155、170。累计到达或超过时限且没有该阶段正常完成反馈时锁存超时；正常反馈恰在时限调用到达时先接受反馈。不同工序不串算时间，全局故障先于正常反馈和超时。

## R12 全局诊断顺序

若调用开始时还未处于锁存故障，按调用开始时的阶段和当前采样输入依次检查，第一项成立即锁存，当前扫描不再正常推进：

1. SafetyOK 为假：1。
2. 周期工序执行中 StopCmd 为真：2；等待或完成不触发此项。
3. 周期工序执行中 AutoMode 为假：3；等待或完成不触发此项。
4. CycleMs 小于等于 0 或大于 100 ms：4。
5. FlowLMin 为 NaN 或正负无穷：900。
6. LevelMm 为 NaN 或正负无穷：901。
7. TemperatureC 为 NaN 或正负无穷：902。
8. CopperGL 为 NaN 或正负无穷：903。
9. AcidGL 为 NaN 或正负无穷：904。
10. CurrentA 为 NaN 或正负无穷：905。
11. CellVoltageV 为 NaN 或正负无穷：906。
12. RectifierAlarm、ShortCircuitAlarm 任一为真，或 GroundProtectionOK 为假：5。
13. 在建立流量至停泵阶段（10、20、25、30、40、50、55、60、70），工艺资格（阴阳极/间距/配方/测量/化学/抽雾/围堰/CampaignId>0）任一不成立，或 CampaignId 与启动时记录不一致：6。
14. 在建立流量至后循环阶段（10–60），PumpReady 不成立、PumpAlarm 为真或 RecirculationPermitted 不成立：7。
15. 在升流至 200A 至后循环阶段（20–60），泵运行/流量窗口（PumpReady/无报警/许可/运行/40–60 L/min）任一不成立：8。
16. 在建立流量至降流阶段（10–50），液位/温度/铜/酸窗口任一不成立，或整流器就绪/冷却/斜率/接地/无报警任一不成立：9。
17. 在建立流量至升流至 1000A 阶段（10–30），EndCampaign 为真：10。
18. 在电积运行阶段（40），EndCampaign 不成立，且 CurrentA/CellVoltageV/RectifierOff/DCIsolated 窗口任一不成立：11。
19. 在后循环或停泵阶段（60–70），零能量证据（CurrentA<=1.0/RectifierOff/DCIsolated/IndependentNoEnergy/CellVoltageV<=0.1）任一不成立：12。
20. 电气反馈矛盾：RectifierOff 为真但 CurrentA>1.0；或 DCIsolated 为真但 CurrentA>1.0；或 IndependentNoEnergy 为真且（CurrentA>1.0 或 CellVoltageV>0.1）：13。
21. 工程测量无效：FlowLMin<0 或>100；LevelMm<0 或>1200；TemperatureC<0 或>100；CopperGL<0 或>100；AcidGL<0 或>300；CurrentA<0 或>1200；CellVoltageV<0 或>5；CampaignId<0：14。

## R13 故障保持

保持首个 FaultCode，后续诊断不覆盖。故障中 RectifierTripRequest 为真，CirculationCmd 按 R10 规则保持或撤销，RectifierEnable 为假，CurrentSetA 为 0.0；不自动重新给整流器送电或开始新作业。发生新故障的同一次调用，即使 ResetCmd 同时为真也不能立刻清除该故障。

## R14 外部恢复

只在调用开始已经处于锁存故障时接受人工复位。ResetCmd 必须成立，并且以下条件必须全部按所列逻辑满足：（（SafetyOK成立，并且CathodesQualified成立，并且AnodesQualified成立，并且SpacingQualified成立，并且RecipeQualified成立，并且MeasurementsValid成立，并且ChemistryQualified成立，并且AcidMistCaptureOK成立，并且ContainmentOK成立，并且CampaignId大于0，并且RectifierReady成立，并且RectifierCoolingOK成立，并且RampConfigured成立，并且GroundProtectionOK成立，并且RectifierAlarm不成立，并且ShortCircuitAlarm不成立，并且CurrentA不大于1.0，并且RectifierOff成立，并且DCIsolated成立，并且IndependentNoEnergy成立，并且CellVoltageV不大于0.1，并且WorkpiecePresent不成立），并且FlowLMin为有限 binary32 数，并且LevelMm为有限 binary32 数，并且TemperatureC为有限 binary32 数，并且CopperGL为有限 binary32 数，并且AcidGL为有限 binary32 数，并且CurrentA为有限 binary32 数，并且CellVoltageV为有限 binary32 数）。满足时清除故障码，返回 已装入合格阴阳极并确认电气隔离；校验电解液及抽雾，不自动加酸或吊装电极（HMI 0）。不额外增加其他输入条件；条件不满足则保持原故障。

有效复位将本周期的事件历史恢复为尚未发生，本批计量值和进度记录恢复为零；累计 GoodCount、RejectCount 保留。本次恢复调用不再处理正常工序或新启动，启动沿仍被观察并消耗。后续非故障调用重新按全局诊断规则检查，非法周期或测量输入不因前次成功恢复而永久豁免。

## R15 状态、数值和互锁约定

Busy 只表示上述周期工序（10–70）；CycleDone 只在完成；Fault 只在锁存故障；FaultCode 在无故障时为零。StateCode、计数及全部输出每次完整更新。

REAL 使用 IEEE 754 binary32，按最近值、偶数舍入；包含 NaN、正负无穷、正负零及次正规数，不用 LREAL 或快速浮点替代。DINT 按有符号 32 位模运算。RectifierEnable 允许与 CirculationCmd 同时为真，送电/降流期间必须保持实际循环；整流使能依赖 R10 的工艺资格与流量窗口。后循环只能在零电流及独立电气隔离已确认后进入，停泵阶段仍逐扫描保持零能量证据；独立后循环释放未到达时不添加强制停泵总时限。

## R98 扫描与边界的共同约定

新实例从等待阶段开始，故障码、累计计数和本批数值记录为零，本周期事件历史均为尚未发生。每个调用只使用一次采样输入。开始时已故障则只处理所列恢复条件；否则先按故障列表的先后顺序锁存第一个全局诊断，命中时不再正常推进。未发生全局故障才处理正常工艺，正常完成反馈或已规定的质量判定优先于同阶段等待超时；一调用最多接受一个工艺阶段规则。

各项时限在累计等待达到或超过门槛时成立，恰好相等也属于到期；不能把“超过”理解为必须再多等一个扫描。进入阶段的扫描不计入新阶段等待，从下一调用开始累加 CycleMs；没有阶段变化的事件确认不清等待时间。各阶段不得串用计时。所有输出在调用末尾按已接受事件和同一采样输入完整更新。

每个扫描都观察启动沿，包括故障和恢复扫描。未被接受的启动不排队，保持按下不能在恢复后自行开始。新故障不能在同一扫描被复位；完成交接和新启动也不能合并为同一调用。累计合格/拒收计数仅在相应完成阶段被新进入时加一，交接及人工复位不清零。REAL 阈值按 binary32 最近偶数舍入解释，DINT 运算遵循有符号32位模语义。
