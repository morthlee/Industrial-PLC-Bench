## R01 交付与接口

编写 IEC 61131-3 ST 功能块 DUT。仅提交完整 ST，注释使用 (* ... *)，不包含 PROGRAM、CONFIGURATION、内联 C 或厂商专有语法。内部存储、阶段表示和控制结构自由，标识符不得与 IEC 类型、内置函数产生大小写不敏感重名。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、FilterInstalled、FilterSeated、BoxDryQualified、PreheatQualified、AlloyMatched、RecipeQualified、MeasurementsValid、ContainmentReady、BypassOpen、EquipmentAlarm、FeedClosed、OutletClosed、DrainsClosed、MetalPresent、NoMetalVerified、EndCampaign、CasterHold、DrainPermit、ReceiverDryQualified、ReceiverCapacityOK、ReceiverRouteVerified、ThermalHoldPermitted。

DINT 输入：CycleMs、BatchId。

REAL 输入：UpstreamMm、DownstreamMm、ThroughLMin、InletLMin、OutletLMin、MeltTempC。

BOOL 输出：Busy、CycleDone、Fault、FeedEnable、OutletEnable、FeedCloseRequest、OutletCloseRequest、DrainOpenRequest、ThermalHoldRequest、DownstreamRunPermit、CasterHoldRequest、CampaignComplete、Quarantine。

DINT 输出：StateCode、FaultCode、GoodCount、RejectCount、RequestedBatchId。

REAL 输出：FeedSetLMin、OutletSetLMin。

SafetyOK 来自外部独立保护系统；监督动作请求不等于执行器真实动作反馈。机械保持、独立联锁、驱动内部闭环及化学/热力过程的实体安全由外部系统承担。本任务只评价规定的接口轨迹，不表示现场安全认证。

## R02 工艺背景与设备分工

铝液陶瓷泡沫过滤单元执行以下工艺：核对炉次、干燥密封滤箱、合格均匀预热记录及实际隔离空箱；限流进铝建立压头，以实际穿过滤板的流量确认润湿；建立实际出口液位与过滤流量，未稳定前不发下游生产许可；连续过滤，液位、流量及压头必须持续合格；停料并核对实际隔离；热态等待干燥接收容器与独立许可；两腔排空；空箱关口确认。压头增大、堵塞、旁路开启或测量失效均撤料和撤下游许可；热管理仅向独立系统请求，不以过滤替代质量检验。

## R03 扫描语义与事件历史

新实例从阶段 0 开始，故障码、GoodCount、RejectCount 为 0，尚未接受任何作业。StartCmd 上升沿为当前真且上一扫描假，未接受的启动不排队。故障调用仅按 R06 复位；正常调用先按 R05 顺序处理首个全局诊断，再按 R04 处理当前阶段第一条满足条件，一扫描最多接受一个工序转换。

进入阶段的扫描不计入该阶段等待，从下一扫描累计 CycleMs。无阶段变化不重新计时；条件取当前输入和更新前的事件历史，所有输出按扫描末尾已接受事件更新。持续过滤 30 和热态等待排空许可 45 没有总时限。

接受启动时记录当时 BatchId，此后 RequestedBatchId 保持该编号，直至接受下一周期或有效复位；新实例或有效复位为零。作业是否已经启动必须按接受启动事件记录，不能以当前液位或 MetalPresent 推断，故障隔离输出遵循 R07。R04 的正常工序必须按润湿确认、过滤建立、隔离断流、许可排空、无金属确认、关排空口的先后推进，不能跳过前序。新周期和有效复位清除上一周期事件历史。内部存储名称、数据结构与状态编码由实现者自行选择。

## R04 工序流程与时限

**阶段 0：核对与启动**
仅在等待阶段接受新的 StartCmd 上升沿，同时要求 AutoMode、WorkpiecePresent、FilterInstalled、FilterSeated、BoxDryQualified、PreheatQualified、AlloyMatched、RecipeQualified、MeasurementsValid、ContainmentReady 成立，BypassOpen、EquipmentAlarm、MetalPresent、EndCampaign、CasterHold 不成立，BatchId 大于 0，UpstreamMm 和 DownstreamMm 均小于等于 2.0 mm，NoMetalVerified 成立，FeedClosed、OutletClosed、DrainsClosed 成立，InletLMin 和 OutletLMin 均小于等于 0.1 L/min。满足时接受新作业进入阶段 10，记录当前 BatchId 为本周期炉次编号，并清除上一周期的后续工序历史。

**阶段 10：限流润湿**
要求 ThroughLMin 大于等于 5.0 L/min 且 MetalPresent 成立，确认润湿，进入阶段 20，记住本周期已确认实际润湿。若累计等待达到或超过 60000 ms 未确认，锁存故障码 110。

**阶段 20：建立流量与液位**
要求 ThroughLMin、InletLMin、OutletLMin 均在 20.0 至 40.0 L/min 之间，FeedClosed 和 OutletClosed 不成立，DownstreamMm 在 40.0 至 110.0 mm 之间，压头差 (UpstreamMm - DownstreamMm) 在 20.0 至 100.0 mm 之间。满足时进入阶段 30，记住本周期过滤工况已建立。若累计等待达到或超过 60000 ms 未确认，锁存故障码 120。

**阶段 30：连续过滤**
持续过滤，无超时。若 EndCampaign 或 CasterHold 任一成立，进入阶段 40，记住本周期已接受停料。

**阶段 40：隔离核对**
要求 FeedClosed、OutletClosed 成立，InletLMin 和 OutletLMin 均小于等于 0.1 L/min，确认实际断流隔离，进入阶段 45，记住本周期入口和出口已经实际隔离。若累计等待达到或超过 5000 ms 未确认，锁存故障码 140。

**阶段 45：热态等待排空许可**
要求 DrainPermit、ReceiverDryQualified、ReceiverCapacityOK、ReceiverRouteVerified 同时成立，进入阶段 50，接受本周期排空授权。无超时。

**阶段 50：两腔排空**
要求 UpstreamMm 和 DownstreamMm 均小于等于 2.0 mm，MetalPresent 不成立，NoMetalVerified 成立，确认排空完成，进入阶段 60，记住本周期两腔已经排空。若累计等待达到或超过 60000 ms 未确认，锁存故障码 150。

**阶段 60：空箱确认**
要求 DrainsClosed 成立，UpstreamMm 和 DownstreamMm 均小于等于 2.0 mm，MetalPresent 不成立，NoMetalVerified 成立，确认空箱，进入阶段 90，记住本周期空箱关口已确认。若累计等待达到或超过 5000 ms 未确认，锁存故障码 160。

**阶段 90：完成交接**
要求 CycleAck 成立且 WorkpiecePresent 不成立，返回阶段 0。进入阶段 90 时 GoodCount 增加一次。91 为保留拒收码，本任务不得主动进入，RejectCount 保持零。

## R05 全局诊断优先级

若调用开始时还未处于锁存故障，按调用开始时的阶段和当前采样输入依次检查，第一项成立即锁存，当前扫描不再正常推进：

1. SafetyOK 为假：1。
2. StopCmd 为真且当前阶段不属于 {0, 90}：2。
3. AutoMode 为假且当前阶段不属于 {0, 90}：3。
4. CycleMs 小于等于 0 或大于 100：4。
5. UpstreamMm 为 NaN 或无穷：900。
6. DownstreamMm 为 NaN 或无穷：901。
7. ThroughLMin 为 NaN 或无穷：902。
8. InletLMin 为 NaN 或无穷：903。
9. OutletLMin 为 NaN 或无穷：904。
10. MeltTempC 为 NaN 或无穷：905。
11. EquipmentAlarm 或 BypassOpen 任一为真：5。
12. 当前阶段属于 {10, 20, 30, 40, 45, 50, 60}，且（工艺资格条件不满足 或 BatchId 不等于本周期接受启动时记录的炉次编号）：6。工艺资格条件指 FilterInstalled、FilterSeated、BoxDryQualified、PreheatQualified、AlloyMatched、RecipeQualified、MeasurementsValid、ContainmentReady 成立，BypassOpen、EquipmentAlarm 不成立，BatchId 大于 0。
13. 当前阶段属于 {10, 20}，且 EndCampaign 或 CasterHold 任一为真：7。
14. 当前阶段属于 {10, 20, 30, 40, 45}，且 DrainsClosed 不成立：8。
15. 当前阶段属于 {45, 50, 60}，且（FeedClosed、OutletClosed 任一不成立 或 InletLMin 大于 0.1 或 OutletLMin 大于 0.1）：9。
16. 当前阶段等于 50，且（DrainPermit、ReceiverDryQualified、ReceiverCapacityOK、ReceiverRouteVerified 任一不成立）：10。
17. MetalPresent 为真，且 MeltTempC 不在 700.0 至 740.0 之间：11。
18. 当前阶段等于 30，且 EndCampaign、CasterHold 不成立，且（ThroughLMin、InletLMin、OutletLMin 任一不在含端点区间 [20.0,40.0] 内 或 FeedClosed、OutletClosed 任一成立 或 DownstreamMm 不在 40.0 至 110.0 之间 或 压头差不在 20.0 至 100.0 之间）：12。
19. UpstreamMm 大于 220.0 或 DownstreamMm 大于 180.0 或 压头差大于 150.0：13。
20. NoMetalVerified 为真，且（MetalPresent 为真 或 UpstreamMm 大于 2.0 或 DownstreamMm 大于 2.0）：14。
21. 任一测量值超出工程合理范围：UpstreamMm 小于 0.0、DownstreamMm 小于 0.0、ThroughLMin 小于 0.0、InletLMin 小于 0.0、OutletLMin 小于 0.0、ThroughLMin 大于 120.0、InletLMin 大于 120.0、OutletLMin 大于 120.0、MeltTempC 小于 0.0、MeltTempC 大于 900.0、BatchId 小于 0：15。

## R06 故障保持与恢复

只在调用开始已经处于锁存故障时接受人工复位。ResetCmd 必须成立，并且以下条件必须全部按所列逻辑满足：（（SafetyOK成立，并且FilterInstalled成立，并且FilterSeated成立，并且BoxDryQualified成立，并且PreheatQualified成立，并且AlloyMatched成立，并且RecipeQualified成立，并且MeasurementsValid成立，并且ContainmentReady成立，并且BypassOpen不成立，并且EquipmentAlarm不成立，并且BatchId大于0，并且UpstreamMm不大于2.0，并且DownstreamMm不大于2.0，并且MetalPresent不成立，并且NoMetalVerified成立，并且FeedClosed成立，并且OutletClosed成立，并且InletLMin不大于0.1，并且OutletLMin不大于0.1，并且DrainsClosed成立，并且WorkpiecePresent不成立），并且UpstreamMm为有限 binary32 数，并且DownstreamMm为有限 binary32 数，并且ThroughLMin为有限 binary32 数，并且InletLMin为有限 binary32 数，并且OutletLMin为有限 binary32 数，并且MeltTempC为有限 binary32 数）。满足时清除故障码，返回 核对炉次、干燥密封滤箱、合格均匀预热记录及实际隔离空箱（HMI 0）。不额外增加其他输入条件；条件不满足则保持原故障。

有效复位将本周期的事件历史恢复为尚未发生，本批计量值和进度记录恢复为零；累计 GoodCount、RejectCount 保留。本次恢复调用不再处理正常工序或新启动，启动沿仍被观察并消耗。后续非故障调用重新按全局诊断规则检查，非法周期或测量输入不因前次成功恢复而永久豁免。

## R07 输出逻辑

StateCode 每扫描取当前工艺阶段码。Busy 仅在阶段不属于 {0, 90, 91, 999} 时成立。CycleDone 仅在阶段属于 {90, 91} 时成立。Fault 仅在阶段等于 999 时成立。FaultCode 在无故障时为零。GoodCount 和 RejectCount 每扫描取当前累计值。

FeedEnable 仅在阶段属于 {10, 20, 30}，且工艺资格条件满足（FilterInstalled、FilterSeated、BoxDryQualified、PreheatQualified、AlloyMatched、RecipeQualified、MeasurementsValid、ContainmentReady 成立，BypassOpen、EquipmentAlarm 不成立，BatchId 大于 0），DrainsClosed 成立，EndCampaign、CasterHold 不成立时成立。

OutletEnable 仅在阶段属于 {20, 30}，且上述工艺资格条件满足，DrainsClosed 成立，EndCampaign、CasterHold 不成立时成立。

FeedCloseRequest 仅在 FeedEnable 不成立时成立。OutletCloseRequest 仅在 OutletEnable 不成立时成立。

DrainOpenRequest 仅在阶段等于 50，且 FeedClosed、OutletClosed 成立，InletLMin 和 OutletLMin 均小于等于 0.1 L/min，DrainPermit、ReceiverDryQualified、ReceiverCapacityOK、ReceiverRouteVerified 成立时成立。

FeedSetLMin 在 FeedEnable 成立时为 30.0 L/min，否则为 0.0。OutletSetLMin 在 OutletEnable 成立时为 30.0 L/min，否则为 0.0。

RequestedBatchId 每扫描输出本周期接受启动时记录的炉次编号，保持规则见 R03。

DownstreamRunPermit 仅在阶段等于 30，且工艺资格条件满足，ThroughLMin、InletLMin、OutletLMin 均在 20.0 至 40.0 之间，FeedClosed、OutletClosed 不成立，DownstreamMm 在 40.0 至 110.0 之间，压头差在 20.0 至 100.0 之间，MeltTempC 在 700.0 至 740.0 之间，EndCampaign、CasterHold 不成立时成立。

CasterHoldRequest 仅在以下任一条件成立时成立：阶段不等于 30；工艺资格条件不满足；ThroughLMin、InletLMin、OutletLMin 任一不在含端点区间 [20.0,40.0] 内 或 FeedClosed、OutletClosed 任一成立 或 DownstreamMm 不在 40.0 至 110.0 之间 或 压头差不在 20.0 至 100.0 之间；MeltTempC 不在 700.0 至 740.0 之间；EndCampaign 或 CasterHold 任一成立。

ThermalHoldRequest 仅在 MetalPresent、ThermalHoldPermitted、ContainmentReady 同时成立时成立。

CampaignComplete 仅在阶段等于 90 时成立。

Quarantine 恰在阶段 999 且本周期已经接受启动时成立；启动前故障不隔离未开始作业，已开始后即使当前无金属也保留该历史，直到有效复位或接受新周期。

## R08 数值与时间语义

所有用下限至上限描述的合格区间均包含两端；上限、下限比较严格按所列大于、小于、大于等于或小于等于执行。

REAL 使用 IEEE 754 binary32，按最近值、偶数舍入；包含 NaN、正负无穷、正负零及次正规数，不用 LREAL 或快速浮点替代。DINT 按有符号 32 位模运算。CycleMs 单位毫秒；其正常合法范围及非法时的诊断按 R05，故障恢复仅按 R06。

持续工艺中，只有明确列出的等待上限才导致超时；没有终止反馈时不得给持续运行阶段添加额外总时限。外部反馈不假设必然最终到达。

## R98 扫描与边界的共同约定

新实例从等待阶段开始，故障码、累计计数和本批数值记录为零，本周期事件历史均为尚未发生。每个调用只使用一次采样输入。开始时已故障则只处理所列恢复条件；否则先按故障列表的先后顺序锁存第一个全局诊断，命中时不再正常推进。未发生全局故障才处理正常工艺，正常完成反馈或已规定的质量判定优先于同阶段等待超时；一调用最多接受一个工艺阶段规则。

各项时限在累计等待达到或超过门槛时成立，恰好相等也属于到期；不能把“超过”理解为必须再多等一个扫描。进入阶段的扫描不计入新阶段等待，从下一调用开始累加 CycleMs；没有阶段变化的事件确认不清等待时间。各阶段不得串用计时。所有输出在调用末尾按已接受事件和同一采样输入完整更新。

每个扫描都观察启动沿，包括故障和恢复扫描。未被接受的启动不排队，保持按下不能在恢复后自行开始。新故障不能在同一扫描被复位；完成交接和新启动也不能合并为同一调用。累计合格/拒收计数仅在相应完成阶段被新进入时加一，交接及人工复位不清零。REAL 阈值按 binary32 最近偶数舍入解释，DINT 运算遵循有符号32位模语义。
