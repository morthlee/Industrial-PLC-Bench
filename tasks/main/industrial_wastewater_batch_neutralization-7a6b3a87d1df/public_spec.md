# 工业废液批次中和：公开控制需求

## R01 交付与接口

为批次废液中和装置编写 IEC 61131-3 ST 功能块 DUT；辅助块在 DUT 之前声明。仅提交完整 ST，使用 `(* ... *)` 注释，不包含 PROGRAM、CONFIGURATION、内联 C 或厂商专有函数。内部变量、状态编码和计时实现由开发者选择，接口名与类型固定。不能将内部变量命名为 IEC 保留字或内置函数名。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、BatchAvailable、TankIntegrityOK、VentOK、InletClosed、OutletClosed、AcidValveClosed、BaseValveClosed、AcidAvailable、BaseAvailable、MixerReady、MixerRunning、ProbeHealthy、TransferPermit、ReceiverReady、SampleBusy、SampleDone、SampleValid、RecoveredEmpty。

DINT 输入：CycleMs。REAL 输入：LevelPct、TankPH、OutletPH、TemperatureC、SamplePH。

DINT 输出：StateCode、FaultCode、GoodCount、RejectCount。BOOL 输出：Busy、CycleDone、Fault、FillCmd、MixerCmd、AcidDoseCmd、BaseDoseCmd、SampleRequest、SampleAck、TransferCmd、BatchRecordReady、ContainmentHold、Quarantine、AbortRequest。

## R02 工艺边界与信号含义

本装置接收已确认化学相容的酸性或碱性废液，依次进液、隔离、混合、加药调节、稳定、独立取样和向下游处理槽转移。只做一次有时限的处理，失败后等待人工处理，不自动循环加药重试或排空。SafetyOK 是独立保护系统许可；TankIntegrityOK、VentOK 分别表示槽体与通风条件，ProbeHealthy 表示仪表系统健康。阀门 Closed 信号是实测关闭反馈，不能用撤销命令代替。MixerReady 表示可启动，MixerRunning 表示实际运行。WorkpiecePresent 沿用统一接口命名，在这里表示待处理批次存在；BatchAvailable 表示上游允许接收。TransferPermit 与 ReceiverReady 必须同时成立才允许向下游转移。

所有液位均为百分数，温度单位为摄氏度。配方阈值是本离线任务的工程假设，不是排放标准。转移目的地是受许可的后续处理槽；完成信号不代表污染物去除或环境达标。化学动力学、有毒气体、反应热、重金属去除及独立安全装置设计不属于此程序。

## R03 扫描与可见阶段

每次调用使用本扫描采样输入，CycleMs 是本次经过的毫秒数。新实例从等待开始，历史事件、故障与累计计数均为空或零。HMI 的 StateCode 固定为：等待 0、进液 10、进液关闭确认 20、搅拌启动确认 25、初混合 30、调节 40、加药关闭确认 50、稳定混合 60、请求取样 70、等待取样完成 75、取样应答 77、转移 80、出口关闭确认 85、完成 90、故障 999。91 保留但本任务不进入，RejectCount 始终为零。

每次调用最多推进一个正常阶段。故障检查使用调用开始时的阶段；调用结束时所有输出反映本次处理后的阶段和同一批采样输入。首次进入阶段的调用不计入该阶段的等待时长，下一次调用开始累计 CycleMs。等待、完成和故障没有等待超时；这些阶段的内部计时值不受接口约束。

## R04 新批次启动

只有等待阶段且 AutoMode、WorkpiecePresent、BatchAvailable、TankIntegrityOK、VentOK、ProbeHealthy、MixerReady、AcidAvailable、BaseAvailable 都成立，四个阀门均关闭，LevelPct 不超过 5，搅拌未运行、取样 Busy 和 Done 均未成立时，新的 StartCmd 上升沿才接受批次。还必须满足 R10 的全局诊断。未被接受的启动不排队；持续按住启动不触发新批次。故障和恢复期间的按键同样被观察，返回等待后必须重新释放再按下。开始批次时清除上一批的完成历史，累计计数保留。

## R05 进液、隔离与初混合

接受批次后请求进液，LevelPct 达到 70 即结束进液并等待 InletClosed。关闭确认后请求搅拌，只有 MixerRunning 成立且液位位于 60 至 80（含端点），才开始初混合。初混合持续 30000 ms 后进入调节。搅拌期间一旦实际运行或处理液位不满足 R10，就故障，不暂停计时等待恢复。不得在未确认进液关闭或搅拌实际运行前开始加药。

## R06 酸碱调节与稳定

调节阶段中，TankPH 大于 8.2 时请求酸，小于 6.8 时请求碱；处于 6.8 至 8.2（含端点）即结束调节。加药还要求本批已完成初混合、搅拌实际运行、液位 60 至 80、进出口均关闭、槽体/通风/仪表健康及对应药剂可用。加酸必须有碱阀关闭反馈，加碱必须有酸阀关闭反馈。酸碱不得同时请求；该阶段任何一种药剂不可用均按 R10 报错。

结束调节后停止两路加药，等待两个加药阀实际关闭，然后进入 30000 ms 稳定混合。稳定期间在线 TankPH 必须持续位于 6.5 至 8.5；越界直接故障，不回到调节或重新计时。

## R07 独立新取样

稳定混合完成后才能请求本批取样。SampleRequest 仅在请求取样阶段、四阀关闭且 TankPH 在 6.5 至 8.5 时成立。必须先看到新的 SampleBusy 且 SampleDone 未成立，才能进入等待完成阶段。之后只有 SampleDone 成立且 SampleBusy 已撤销，才检查结果：SampleValid 成立且 SamplePH 在 6.5 至 8.5 时接受，否则锁存故障码 175。不能直接使用旧 Done 或仅凭在线 TankPH 放行。

接受结果后进入应答阶段，SampleAck 持续成立。等待 Busy 和 Done 均清除，同时 TransferPermit、ReceiverReady 成立，才进入转移。等待完成阶段若 Busy 和 Done 都消失，按 R10 报错；不得把消失解释为成功。

## R08 受监测转移与完成交接

转移必须以本批稳定和独立取样均成功为前提，且当前进液阀、酸阀、碱阀均关闭，TankPH 与 OutletPH 都在 6.5 至 8.5，槽体、通风、仪表健康，TransferPermit 与 ReceiverReady 均成立。许可或在线 pH 不再满足即按 R10 故障，撤销转移请求，不能仅使用先前合格结果。

转移中 LevelPct 降至 5 或以下即结束转移，并单独等待 OutletClosed 和空槽液位确认；确认后进入完成，GoodCount 只增加一次。完成保持 CycleDone 与 BatchRecordReady，直到 CycleAck 成立且 WorkpiecePresent 已撤销才回等待。交接和新启动不能在同一次调用发生。计数不因完成交接或故障复位清零。

## R09 时限与边界优先级

进液、进液关闭、搅拌启动、初混合、调节、加药关闭、稳定混合、请求取样、等待完成、取样应答、转移和出口关闭，各阶段独立允许最多 120000 ms。没有正常阶段完成条件而达到或超过时限时，故障码为该 HMI 阶段码加 200。初混合和稳定混合的正常持续时间分别仍为 30000 ms。

R10 全局诊断先于正常推进和超时。如果没有全局故障且正常完成条件恰在时限所在调用到达，应接受正常完成；取样结果错误的 175 也先于该阶段超时。阶段间不得串用时间；无时限阶段的内部时钟值可以自由选择。

## R10 全局故障与优先级

尚未锁存故障时，每次调用先按以下顺序检查，以第一个成立项为本次唯一诊断，立即进入故障；所有区间包含端点。已经锁存故障时按 R11 恢复规则处理，不覆盖原诊断。

1. SafetyOK 撤销：1。
2. 活动作业阶段收到 StopCmd：2；等待、完成不适用。
3. 活动作业阶段失去 AutoMode：3；等待、完成不适用。
4. CycleMs 小于等于 0 或大于 100：4。
5. 任意 REAL 输入为 NaN 或正负无穷：依 LevelPct、TankPH、OutletPH、TemperatureC、SamplePH 的顺序，诊断码分别为 900、901、902、903、904。有限性检查先于下面工艺范围检查。
6. LevelPct 小于 0 或大于 80：5。
7. TankPH、OutletPH、SamplePH 任一小于 0 或大于 14：6。
8. TemperatureC 小于 5 或大于 45：7。
9. TankIntegrityOK、VentOK、ProbeHealthy 任一撤销：8。
10. 从搅拌启动直到完成（25、30、40、50、60、70、75、77、80、85、90），InletClosed 撤销：9。
11. 从进液到取样应答（10、20、25、30、40、50、60、70、75、77），OutletClosed 撤销：10。
12. 初混合、调节、加药关闭、稳定、请求取样、等待取样或取样应答（30、40、50、60、70、75、77），MixerRunning 不成立或液位不在 60 至 80：11。
13. 进液、进液关闭、搅拌启动、初混合、稳定、请求取样、等待取样、应答、转移、出口关闭或完成（10、20、25、30、60、70、75、77、80、85、90）任一加药阀不关闭：12。调节和加药关闭确认不适用此项。
14. 稳定、请求取样、等待取样、应答或转移（60、70、75、77、80），TankPH 不在 6.5 至 8.5：13。
15. 转移阶段失去 TransferPermit 或 ReceiverReady，或 OutletPH 不在 6.5 至 8.5：14。
16. SampleBusy 和 SampleDone 同时成立：15。
17. 请求取样、等待完成和应答之外的阶段出现 SampleBusy：16。
18. 等待取样完成和应答之外的阶段出现 SampleDone：17。
19. 等待取样完成阶段 SampleBusy、SampleDone 均未成立：18。
20. 调节阶段 AcidAvailable 或 BaseAvailable 撤销：19。

未标阶段范围的检查也适用于等待与完成。初始化输出零值不表示首扫描可以跳过诊断。

## R11 故障锁存与人工恢复

故障期间保留首个 FaultCode，停止全部正常动作；ContainmentHold、AbortRequest 成立，不自动排空。若本批已经到达进液完成门槛，故障时 Quarantine 成立；此历史持续到接受下一批或完成有效人工复位，不用当前液位推断，排空后仍可保留。尚未达到进液完成门槛的故障不置 Quarantine。

仅当 ResetCmd、SafetyOK、RecoveredEmpty、TankIntegrityOK、VentOK、ProbeHealthy 成立，WorkpiecePresent 撤销，LevelPct 不超过 5，四阀关闭，搅拌未运行，取样 Busy 和 Done 均撤销，且所有 REAL 输入有限，才接受复位。复位清故障和本批历史，返回等待，保留累计计数，不在同一扫描启动新批次。该恢复判据不额外要求 AutoMode、CycleMs、药剂供应或未列出的工艺范围；后续等待扫描仍按 R10 检查。非法条件下的复位不解除故障。

## R12 命令与状态输出

Busy 仅在活动作业阶段成立；CycleDone、BatchRecordReady 仅在完成成立；Fault 仅在故障成立。FaultCode 无故障时为零。每扫描完整更新输出，未要求的命令均撤销，避免残留。

FillCmd 仅在进液阶段请求，另外要求出口、酸阀、碱阀关闭，液位小于 80，槽体/通风/仪表健康。MixerCmd 在搅拌启动、初混合、调节、加药关闭、稳定、请求取样、等待取样、应答及转移阶段请求，且液位至少 10、槽体/通风/仪表健康；它不等于已经得到 MixerRunning。其他阶段不请求搅拌。AcidDoseCmd、BaseDoseCmd、SampleRequest、SampleAck、TransferCmd 分别遵循 R06–R08；ContainmentHold、Quarantine、AbortRequest 遵循 R11。进液和转移绝不同时请求。

## R13 数值语义与实现自由

REAL 为 IEEE 754 binary32，十进制阈值按最近偶数舍入为 binary32 后比较，不使用 LREAL 中间值或 fast-math。NaN 的具体载荷和浮点异常标志不对外可见；NaN 与无穷必须按 R10 处理。DINT 使用有符号 32 位模运算。扫描时长合法范围为 1 至 100 ms，非法时的诊断和故障中恢复按 R10、R11。

公开要求约束输出轨迹、相应事件历史及超时行为；不规定某个内部计时器、锁存变量名称或状态存储结构。新实例、有效复位和接受新批次时应满足以上可见初始化约定，不应因内部表示不同而改变外部行为。
