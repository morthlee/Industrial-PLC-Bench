## R01 交付与接口

编写 IEC 61131-3 ST 功能块 DUT，辅助 FB 在 DUT 前声明。只提交完整 ST，注释使用 (* ... *)，不包含 PROGRAM、CONFIGURATION、内联 C、厂家专有语法。内部存储和控制结构可自行选择，标识符不得与 IEC 类型、内置函数产生大小写不敏感重名。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、SlurryReady、ClothAligned、MembraneHealthy、PackOpen、PackClosed、PackClamped、TrayOpen、TrayClosed、FiltratePathOpen、FeedValveClosed、MembraneSupplyClosed、AirValveClosed、AirFlowOK、ZeroEnergyPermit、ConveyorReady、ConveyorClear、ShifterHome、ShifterMoving、CakeDischargeDone、RecoveredEmpty。

DINT 输入：CycleMs，单位 ms。

REAL 输入：ChamberBar、MembraneBar、FiltrateLpm。

DINT 输出：StateCode、FaultCode、GoodCount、RejectCount。

BOOL 输出：Busy、CycleDone、Fault、ClosePackCmd、ClampHoldCmd、FiltrateOpenCmd、FeedCmd、SqueezeCmd、BlowCmd、DepressurizeCmd、TrayCloseCmd、TrayOpenCmd、OpenPackCmd、DischargeCmd、ContainmentHold、AbortRequest、BatchRecordReady、Quarantine。

SafetyOK 是外部独立保护系统许可；监督动作请求不等于执行器真实动作反馈。机械保持、独立联锁、驱动内部闭环及化学/热力过程的实体安全由外部系统承担。本任务只评价规定的接口轨迹，不表示现场安全认证。

## R02 工艺与设备分工

矿浆压滤单元执行以下工艺序列：闭合压紧及接液盘隔离→实测初始滤液→高压低尾流并满足最短过滤时间→进料阀隔离→隔膜后腔水压压榨→供水隔离并保持压榨→合格气流吹干→滤室和隔膜后腔分别泄压→独立无压许可→开接液盘→开滤板→本周期卸饼→移板归位及输送清空。

PLC 负责工艺顺序控制、状态监督及请求/应答握手。专用运动控制器或执行器负责机械动作、阀门开关及内部保护。PLC 发出的命令（如 ClosePackCmd）是请求电平，需等待对应的反馈信号（如 PackClosed）确认动作完成。外部系统负责安全联锁、机械保持及过程物理量的最终执行。

## R03 初值、扫描语义与事件历史

新实例从等待 0 开始，故障码、GoodCount、RejectCount 为零。公开 HMI 码固定为：等待 0、压紧 10、进浆 20、过滤 25、停浆 30、供水 40、压榨 45、关供水 50、吹干准备 55、吹干 60、泄压 65、开接液盘 70、开滤板 75、卸饼 80、归位 85、完成 90、故障 999。91 保留且不主动进入，RejectCount 保持零。

每扫描最多推进一个正常工序，输出反映扫描末尾已接受事件。进入工序扫描不计入该工序等待，从下一调用累加 CycleMs；等待、完成和故障不设工序超时。

动作许可取决于本周期实际已经接受的工序确认：初始滤液已流出、最短过滤及高压低尾流已确认充满、合格压榨尾流已确认、合格气流吹干已完成、两腔低压且独立无压许可已确认、卸饼反馈已收到。这些事实按 R05–R09 的条件和顺序建立，其余扫描保持；新周期或 R12 的有效人工复位清除，失败的复位请求不清历史。初始滤液已确认的事实还决定故障隔离输出，不能由当前流量替代。内部变量名、位数和存储方式不限，不要求声明任何特定标志变量。

## R04 新周期启动

只在等待阶段（0）接受新的 StartCmd 上升沿，同时要求 AutoMode、WorkpiecePresent、SlurryReady、ClothAligned、MembraneHealthy、PackOpen、ShifterHome、ConveyorReady、FeedValveClosed、MembraneSupplyClosed、AirValveClosed 成立，PackClosed、PackClamped、ShifterMoving、CakeDischargeDone 均不成立。且 ChamberBar ≤ 0.1 且 MembraneBar ≤ 0.1。全局故障仍优先。未满足条件的启动不排队，持续按住不重复触发；在故障或恢复中按住的启动也必须释放后再按才能开始。接受启动时，所有事件历史标志复位为不成立。

## R05 压紧与进浆

接受周期后进入压紧阶段（10），请求 ClosePackCmd。收到 PackClosed、PackClamped、TrayClosed 为真且 PackOpen、TrayOpen 为假后进入进浆阶段（20）。进浆阶段请求 FiltrateOpenCmd 和 FeedCmd。确认 FiltratePathOpen、ChamberBar ≥ 1.0 且 FiltrateLpm ≥ 1.0 时，记住本周期已确认实际滤液流出，并进入过滤阶段（25）。若压紧或进浆阶段等待达到或超过 60000 ms，锁存超时故障（110 或 120）。

## R06 过滤与停浆

过滤阶段（25）要求累计等待 ≥ 30000 ms，且 ChamberBar ≥ 6.0，FiltrateLpm ≤ 0.5 时，记住本周期已完成充满判定，并进入停浆阶段（30）。若过滤阶段等待达到或超过 60000 ms，锁存超时故障（125）。停浆阶段（30）确认 FeedValveClosed 后进入供水阶段（40）。若停浆阶段等待达到或超过 60000 ms，锁存超时故障（130）。

## R07 压榨与吹干

供水阶段（40）确认 MembraneBar ≥ 8.0 后进入压榨阶段（45）。若供水阶段等待达到或超过 60000 ms，锁存超时故障（140）。压榨阶段（45）要求累计等待 ≥ 20000 ms 且 FiltrateLpm ≤ 0.2 时，记住本周期已完成压榨，并进入关供水阶段（50）。若压榨阶段等待达到或超过 60000 ms，锁存超时故障（145）。关供水阶段（50）确认 MembraneSupplyClosed 后进入吹干准备阶段（55）。若关供水阶段等待达到或超过 60000 ms，锁存超时故障（150）。吹干准备阶段（55）确认 AirFlowOK 且 ChamberBar ≥ 2.0 后进入吹干阶段（60）。若吹干准备阶段等待达到或超过 60000 ms，锁存超时故障（155）。吹干阶段（60）累计等待 ≥ 10000 ms 时，记住本周期已完成吹干，并进入泄压阶段（65）。若吹干阶段等待达到或超过 60000 ms，锁存超时故障（160）。

## R08 泄压与开板

泄压阶段（65）确认 FeedValveClosed、MembraneSupplyClosed、AirValveClosed、ChamberBar ≤ 0.1、MembraneBar ≤ 0.1 且 ZeroEnergyPermit 成立时，记住本周期已确认两腔泄压及独立无压许可，并进入开接液盘阶段（70）。若泄压阶段等待达到或超过 60000 ms，锁存超时故障（165）。开接液盘阶段（70）确认 TrayOpen 且 TrayClosed 不成立后进入开滤板阶段（75）。若开接液盘阶段等待达到或超过 60000 ms，锁存超时故障（170）。开滤板阶段（75）确认 PackOpen、PackClosed 不成立、PackClamped 不成立后进入卸饼阶段（80）。若开滤板阶段等待达到或超过 60000 ms，锁存超时故障（175）。

## R09 卸饼与完成

卸饼阶段（80）确认 CakeDischargeDone 后，记住本周期已收到卸饼完成反馈，并进入归位阶段（85）。若卸饼阶段等待达到或超过 60000 ms，锁存超时故障（180）。归位阶段（85）确认 ShifterHome、ShifterMoving 不成立、ConveyorClear 后进入完成阶段（90）。若归位阶段等待达到或超过 60000 ms，锁存超时故障（185）。完成阶段（90）需 CycleAck 且 WorkpiecePresent 为假才回等待；确认调用不同时接受新周期。GoodCount 只在进入完成时增加一次，持续完成不得重复增加。计数不因确认或故障复位清零。

## R10 工艺指令与输出

ClosePackCmd 仅在压紧阶段（10）为真。
ClampHoldCmd 在压紧、进浆、过滤、停浆、供水、压榨、关供水、吹干准备、吹干、泄压、开接液盘及故障阶段为真。
FiltrateOpenCmd 在进浆、过滤、停浆、供水、压榨、关供水、吹干准备、吹干、泄压及故障阶段为真。
FeedCmd 恰在进浆、过滤阶段，且 PackClosed、PackClamped、TrayClosed、FiltratePathOpen、MembraneHealthy 为真，PackOpen、TrayOpen 为假时为真。
SqueezeCmd 恰在供水、压榨阶段，本周期已按 R06 确认充满（最少 30000 ms 过滤、ChamberBar ≥ 6.0 且 FiltrateLpm ≤ 0.5），且 FeedValveClosed、PackClosed、PackClamped、TrayClosed、FiltratePathOpen、MembraneHealthy 为真，PackOpen、TrayOpen 为假时为真；仅曾见初始滤液不足以建立这项前序义务。
BlowCmd 恰在吹干准备、吹干阶段，本周期压榨已完成，且 FeedValveClosed、MembraneSupplyClosed、PackClosed、PackClamped、TrayClosed、FiltratePathOpen 为真、MembraneBar ≥ 8.0、PackOpen 和 TrayOpen 为假时为真。
DepressurizeCmd 在泄压、开接液盘、开滤板、卸饼、归位、完成及故障阶段为真。
TrayCloseCmd 在压紧、进浆、过滤、停浆、供水、压榨、关供水、吹干准备、吹干、泄压阶段为真。
TrayOpenCmd 恰在开接液盘、开滤板、卸饼、归位阶段，本周期已确认两腔泄压，且 ZeroEnergyPermit、FeedValveClosed、MembraneSupplyClosed、AirValveClosed 为真，ChamberBar ≤ 0.1、MembraneBar ≤ 0.1 时为真。
OpenPackCmd 恰在开滤板、卸饼、归位阶段，本周期已确认两腔泄压，且 ZeroEnergyPermit、TrayOpen、FeedValveClosed、MembraneSupplyClosed、AirValveClosed 为真、TrayClosed 为假、ChamberBar ≤ 0.1、MembraneBar ≤ 0.1 时为真。
DischargeCmd 恰在卸饼阶段，本周期吹干和两腔泄压均已确认，且 ZeroEnergyPermit、ConveyorReady、PackOpen、TrayOpen、FeedValveClosed、MembraneSupplyClosed、AirValveClosed 为真，PackClosed、PackClamped、TrayClosed 为假，ChamberBar ≤ 0.1、MembraneBar ≤ 0.1 时为真。
ContainmentHold 仅在故障阶段为真。
AbortRequest 仅在故障阶段为真。
BatchRecordReady 仅在完成阶段为真。
Quarantine 恰在故障阶段且本周期已确认初始滤液流出时为真；其历史不因当前滤液停止而撤销，有效复位或新周期才清除。

未要求的 BOOL 动作每次都写 FALSE，不能保留旧命令。

## R11 全局诊断顺序

若调用开始时还未处于锁存故障，按调用开始时的阶段和当前采样输入依次检查，第一项成立即锁存，当前扫描不再正常推进：

1. SafetyOK 为假：1。
2. 周期工序执行中 StopCmd 为真：2；等待或完成不触发此项。
3. 周期工序执行中 AutoMode 为假：3；等待或完成不触发此项。
4. CycleMs 不在 1–100 ms（含边界）：4。
5. ChamberBar 为 NaN 或正负无穷：900。
6. MembraneBar 为 NaN 或正负无穷：901。
7. FiltrateLpm 为 NaN 或正负无穷：902。
8. ChamberBar < 0.0 或 > 7.0：5。
9. MembraneBar < 0.0 或 > 10.0：6。
10. FiltrateLpm < 0.0 或 > 8.0：7。
11. PackOpen 与 PackClosed 同时为真，或 TrayOpen 与 TrayClosed 同时为真：8。
12. 进浆至开接液盘阶段（20-70），PackClosed、PackClamped 任一不成立或 PackOpen 成立：9。
13. 进浆至泄压阶段（20-65），TrayClosed 不成立或 TrayOpen 成立：10。
14. 进浆至吹干阶段（20-60），ClothAligned 或 MembraneHealthy 不成立：11。
15. 过滤至吹干阶段（25-60），FiltratePathOpen 不成立：12。
16. 供水至完成阶段（40-90），FeedValveClosed 不成立：13。
17. 压榨至吹干阶段（45-60），MembraneBar < 8.0：14。
18. 吹干准备至完成阶段（55-90），MembraneSupplyClosed 不成立：15。
19. 吹干阶段（60），AirFlowOK 不成立或 ChamberBar < 2.0：16。
20. 开接液盘至完成阶段（70-90），ZeroEnergyPermit 不成立，或 FeedValveClosed、MembraneSupplyClosed、AirValveClosed、ChamberBar ≤ 0.1、MembraneBar ≤ 0.1 不全部成立：17。
21. 开滤板至归位阶段（75-85），TrayOpen 不成立或 TrayClosed 成立：18。
22. 卸饼至归位阶段（80-85），PackOpen 不成立、PackClosed 成立、PackClamped 成立或 ConveyorReady 不成立：19。
23. 压紧至开滤板阶段（10-75），CakeDischargeDone 成立：20。

## R12 故障保持与恢复

只在调用开始已经处于锁存故障时接受人工复位。ResetCmd 必须成立，并且以下条件必须全部按所列逻辑满足：（（SafetyOK成立，并且RecoveredEmpty成立，并且WorkpiecePresent不成立，并且MembraneHealthy成立，并且ClothAligned成立，并且PackOpen成立，并且PackClosed不成立，并且PackClamped不成立，并且ShifterHome成立，并且ShifterMoving不成立，并且ZeroEnergyPermit成立，并且FeedValveClosed成立，并且MembraneSupplyClosed成立，并且AirValveClosed成立，并且ChamberBar不大于0.1，并且MembraneBar不大于0.1），并且ChamberBar为有限 binary32 数，并且MembraneBar为有限 binary32 数，并且FiltrateLpm为有限 binary32 数）。满足时清除故障码，返回 空压滤机与新矿浆批次待命，排除陈旧卸饼完成（HMI 0）。不额外增加其他输入条件；条件不满足则保持原故障。

有效复位将本周期的事件历史恢复为尚未发生，本批计量值和进度记录恢复为零；累计 GoodCount、RejectCount 保留。本次恢复调用不再处理正常工序或新启动，启动沿仍被观察并消耗。后续非故障调用重新按全局诊断规则检查，非法周期或测量输入不因前次成功恢复而永久豁免。

## R13 状态、数值和互锁约定

Busy 只表示上述周期工序；CycleDone 只在完成；Fault 只在锁存故障；FaultCode 在无故障时为零。StateCode、计数及全部输出每次完整更新。

REAL 使用 IEEE 754 binary32，按最近值、偶数舍入；包含 NaN、正负无穷、正负零及次正规数，不用 LREAL 或快速浮点替代。DINT 按有符号 32 位模运算。压紧与开板不得同时请求；FeedCmd 必须有压紧和滤液通路；SqueezeCmd 必须以本周期已确认充满及进料隔离为前提；BlowCmd 必须以本周期已完成压榨及供水隔离为前提；DischargeCmd 必须以本周期已完成吹干和两腔泄压为前提。

## R98 扫描与边界的共同约定

新实例从等待阶段开始，故障码、累计计数和本批数值记录为零，本周期事件历史均为尚未发生。每个调用只使用一次采样输入。开始时已故障则只处理所列恢复条件；否则先按故障列表的先后顺序锁存第一个全局诊断，命中时不再正常推进。未发生全局故障才处理正常工艺，正常完成反馈或已规定的质量判定优先于同阶段等待超时；一调用最多接受一个工艺阶段规则。

各项时限在累计等待达到或超过门槛时成立，恰好相等也属于到期；不能把“超过”理解为必须再多等一个扫描。进入阶段的扫描不计入新阶段等待，从下一调用开始累加 CycleMs；没有阶段变化的事件确认不清等待时间。各阶段不得串用计时。所有输出在调用末尾按已接受事件和同一采样输入完整更新。

每个扫描都观察启动沿，包括故障和恢复扫描。未被接受的启动不排队，保持按下不能在恢复后自行开始。新故障不能在同一扫描被复位；完成交接和新启动也不能合并为同一调用。累计合格/拒收计数仅在相应完成阶段被新进入时加一，交接及人工复位不清零。REAL 阈值按 binary32 最近偶数舍入解释，DINT 运算遵循有符号32位模语义。
