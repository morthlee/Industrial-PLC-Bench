# 钢坯连铸二次冷却监督：公开工艺需求

## R01 交付与接口

编写 IEC 61131-3 ST 功能块 DUT，辅助 FB 在 DUT 前声明。只提交完整 ST，注释使用 (* ... *)，不用 PROGRAM、CONFIGURATION、内联 C 或厂家语法。内部实现自由，避免 IEC 大小写不敏感保留名称冲突。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、HeatMatched、SteelGradeQualified、CoolingTableQualified、EmergencyRecipeQualified、SpeedValid、FlowMetersValid、PressureValid、PumpReady、PumpRunning、PumpAlarm、FilterReady、EndCast、CastActive、HotMetalPresent、TailClearVerified、IndependentReleaseVerified。DINT 输入 CycleMs（ms）。REAL 输入 CastSpeedMMin（m/min）、HeaderBar（bar）、Zone1LMin、Zone2LMin、Zone3LMin（L/min）。

DINT 输出：StateCode、FaultCode、GoodCount、RejectCount。BOOL 输出：Busy、CycleDone、Fault、CoolingPumpCmd、CasterRunPermit、CasterHoldRequest、EmergencyCoolingDemand、ResidualCooling、CampaignComplete。REAL 输出：Zone1SetLMin、Zone2SetLMin、Zone3SetLMin。

## R02 工艺与边界

监督连铸二冷三区供水：炉次和钢种水表核对、总管建压、流量建立、持续浇铸、拉速跨档重新跟踪、结束后尾坯冷却、独立确认冷态释放后停泵断流。WorkpiecePresent 表示有待执行作业，HeatMatched 是炉次核对，SteelGradeQualified/CoolingTableQualified/EmergencyRecipeQualified 分别表示钢种、常规水表、应急配方已被外部工艺工程确认。测量有效性分别由 SpeedValid、FlowMetersValid、PressureValid 提供。

SafetyOK、尾坯清空 TailClearVerified、独立释放 IndependentReleaseVerified 来自外部系统。流量闭环、冗余供水、紧急停机和硬件保护不由本 FB 实现。下述给定水表用于本离线案例，不是任意钢种的现场生产配方。请求冷却不等于实际冷却送达，泵请求也不能在泵故障时凭空保证供水。

## R03 扫描语义与公开状态

新实例处于等待，故障码、GoodCount、RejectCount 为零，尚未建立供水。StateCode：等待 0、建压 10、流量调整 20、持续运行 30、尾坯余冷 40、冷态停泵 50、作业完成 90、故障 999；91 不使用，RejectCount 保持零。

每次最多推进一个正常工序，输出反映本次结束时的状态和已接受事件。进入有时限工序的调用不计入其后续等待，从下一调用累加 CycleMs。持续运行和尾坯余冷允许无限持续，不能人为要求 EndCast 或清空反馈最终到达；等待、完成、故障也不设置工序超时。

## R04 启动条件和水表

只在等待接受新的 StartCmd 上升沿，要求 AutoMode、WorkpiecePresent、HeatMatched、SteelGradeQualified、CoolingTableQualified、EmergencyRecipeQualified、SpeedValid、FlowMetersValid、PressureValid、PumpReady、FilterReady、TailClearVerified、IndependentReleaseVerified 均为真，PumpAlarm、CastActive、HotMetalPresent、PumpRunning 均为假，三区实测流量各不大于 0.1。全局诊断优先。失败启动不排队，持续按住和故障中已消耗的启动均不能自行触发后续周期。

开始作业时按当前拉速锁定一个水表区间：小于 0.8 为低档，[0.8,1.2] 为中档，大于 1.2 为高档。对应三区常规设定依次为低档 (60,40,20)、中档 (90,60,30)、高档 (120,80,40)。三区实测允许窗口为：低档 [54,66]/[36,44]/[18,22]，中档 [81,99]/[54,66]/[27,33]，高档 [108,132]/[72,88]/[36,44]；全部含边界，单位 L/min。

## R05 建压和流量调整

接受周期后请求泵运行。建压阶段同时满足 PumpReady、非 PumpAlarm、FilterReady、PumpRunning，且 HeaderBar 在 [2,6] 后，记录供水已实际建立并进入流量调整。从此产生需持续保障冷却的历史，不能仅因热坯输入暂时消失而忘记。

流量调整使用此前锁定的水表档位；三区流量都进入相应窗口才进入持续运行。调整期间不反复改选档位。建压和流量调整各 5000 ms 超时，故障码为 110、120；正常反馈在时限边界优先于超时，全局故障仍先处理。

## R06 持续运行与换档

持续运行没有总时限。EndCast 为真时优先转尾坯余冷，不再处理同扫描的换档。否则当前拉速所属档位与锁定档位不同时，更新档位并重新进入流量调整，当扫描撤回浇铸许可，待新流量建立。只有持续运行阶段处理拉速跨档；投运或调整中沿用已锁定档位。

没有结束、没有换档时，如任何一区流量离开当前档位窗口，按 R09 报故障；不能把持续失流当作无限调整。换档扫描不以旧档位流量失配报此故障，而是进入有 5000 ms 时限的调整。

## R07 余冷、停泵和完成

EndCast 后持续请求尾坯余冷，三区设定改为 (30,20,10)。即使浇铸已结束，只要 CastActive 或 HotMetalPresent 仍真，或任一 TailClearVerified、IndependentReleaseVerified 不成立，都不能停冷。

只有非 CastActive、非 HotMetalPresent、TailClearVerified、IndependentReleaseVerified 同时成立，才进入冷态停泵并解除之前建立的冷却需求。停泵阶段请求关闭，等待 PumpRunning 为假且三区流量各 ≤0.1 后完成；5000 ms 未收到停泵断流确认则故障 150，正常完成在边界优先。

进入完成只将 GoodCount 增加一次，表示供水作业结束，不代表钢坯冶金质量合格。完成需 CycleAck 且 WorkpiecePresent 为假才回等待，确认扫描不开始新周期，累计数不因确认或复位清零。

## R08 浇铸许可与输出

CasterRunPermit 只在本次结束于持续运行、且当前炉次/钢种/常规配方/应急配方均合格、三种测量有效、PumpReady、非 PumpAlarm、FilterReady、PumpRunning、HeaderBar 在 [2,6]、三区流量符合锁定档位窗口、EndCast 为假时成立；其余情况 CasterHoldRequest 为真。二者互斥。

CoolingPumpCmd 在建压、调整、持续运行、余冷为真。在故障中，如果此前已建立且未解除冷却需求，或者当前 HotMetalPresent/CastActive 任一为真，也必须保持泵请求并提出 EmergencyCoolingDemand。等待或完成时若突然发现 HotMetalPresent/CastActive，同样提出应急冷却；不自动把阶段改为运行。

三区设定：余冷及上述应急冷却时用 (30,20,10)，优先于常规水表；建压/调整/持续运行用锁定档位常规值；其余为零。ResidualCooling 只表示余冷，CampaignComplete 只表示完成。Busy 只在 10/20/30/40/50，CycleDone 在 90，Fault 在 999，FaultCode 无故障为零。每次完整更新全部输出。

## R09 全局故障顺序

调用开始尚未处于故障时，按开始阶段和当前输入依次检查，锁存首项，不再执行本扫描正常转换：

1. SafetyOK 为假：1；撤销浇铸许可，但仍按 R08 保留所需冷却请求。
2. 正在执行 10/20/30/40/50 且 StopCmd 为真：2。
3. 上述执行阶段 AutoMode 为假：3。
4. CycleMs 不在闭区间 1–100：4。
5. CastSpeedMMin、HeaderBar、Zone1LMin、Zone2LMin、Zone3LMin 依次发现 NaN/正负无穷：分别 900、901、902、903、904。
6. 执行阶段中炉次、钢种、常规配方、应急配方任一不合格，或任一测量有效性撤销，或 PumpAlarm、非 PumpReady、非 FilterReady：5。
7. 调整、持续运行或余冷期间供水条件丢失，即 PumpReady/FilterReady/PumpRunning 有假、PumpAlarm 为真或 HeaderBar 不在 [2,6]：6。
8. 持续运行中、非 EndCast、当前拉速仍属于锁定档位，但三区实际流量不满足该档位窗口：7。
9. 冷态停泵中不再满足“非 CastActive、非 HotMetalPresent、TailClearVerified、IndependentReleaseVerified”四项同时成立：8。
10. CastSpeedMMin 不在 [0,2]、HeaderBar 不在 [0,10]，或任一区流量不在 [0,200]：9。工程量范围检查在上述故障之后，边界值合法。

## R10 故障历史与应急冷却

首故障锁存，后续诊断不能覆盖，新故障不能被同扫描 ResetCmd 清掉。故障不自动退出，不恢复浇铸许可。故障中是否保持应急冷却取决于已经建立且未解除的冷却历史或当前热态/浇铸状态；不能只看某一个当前输入。尚未建压且没有热态/浇铸时故障不应凭空保持冷却。已经冷态释放后的故障则按当前热态判断。

## R11 外部恢复

已处于故障时，只在 ResetCmd、SafetyOK、HeatMatched、SteelGradeQualified、CoolingTableQualified、EmergencyRecipeQualified、SpeedValid、FlowMetersValid、PressureValid、TailClearVerified、IndependentReleaseVerified 为真，CastActive、HotMetalPresent、WorkpiecePresent 为假，且全部五个 REAL 输入有限时，清故障及本次作业历史回等待。复位保留累计数，不在本扫描启动供水。

本恢复条件不额外依赖 AutoMode、StartCmd、CycleAck、EndCast、CycleMs、PumpReady、PumpRunning、PumpAlarm、FilterReady、压力/流量工程范围或断流阈值；恢复必须以这里指定的独立冷态释放条件为准，正常诊断在后续正常扫描重新生效。

## R12 数值与实现自由

REAL 为 IEEE 754 binary32，最近值、偶数舍入，边界常数按 binary32 解释；需处理 NaN、正负无穷、正负零和次正规数，不用 LREAL/快速浮点替代。DINT 采用有符号 32 位模运算。内部阶段编码、计时、启动沿及冷却历史的存储方式自由，不输出这些私有存储。只固定公开接口、工艺时序、历史所决定的输出和诊断优先级。
