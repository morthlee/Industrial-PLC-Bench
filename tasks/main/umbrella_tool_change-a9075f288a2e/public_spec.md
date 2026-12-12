## R01 交付与接口

编写 IEC 61131-3 ST 功能块 DUT。仅提交完整 ST，注释使用 (* ... *)，不包含 PROGRAM、CONFIGURATION、内联 C 或厂商专有语法。内部变量、辅助块、阶段表示和存储布局自由，标识符不得与 IEC 类型、内置函数产生大小写不敏感重名。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、AirOK、SpindleStopped、SpindleOriented、ZAtChangeHeight、ZClear、ShuttleOut、ShuttleAtSpindle、SpindleClamped、SpindleReleased、SpindleToolPresent、OldPocketLoaded、NewPocketLoaded、CarouselBusy、MagazineAlarm。DINT 输入：CycleMs（单位 ms）、CurrentPocket。

BOOL 输出：Busy、CycleDone、Fault、OrientCmd、ShuttleInCmd、ShuttleOutCmd、ToolReleaseCmd、ToolClampCmd、ZUpCmd、ZDownCmd、IndexExecute、IndexAbort、NewToolConfirmed。DINT 输出：StateCode、FaultCode、GoodCount、RejectCount、TargetPocket。

SafetyOK 来自外部独立保护系统，本任务不实现安全控制器。监督动作请求不等于执行器真实动作反馈。机械保持、独立联锁、驱动内部闭环及化学/热力过程的实体安全由外部系统承担。本任务只评价规定的接口轨迹，不表示现场安全认证。

## R02 设备分工与工艺流程

本单元执行伞形刀库支承交接与自动换刀。工艺顺序为：刀盘移入支承旧刀 → 松刀 → 主轴上升把旧刀留在刀盘 → 刀盘索引 → 主轴接取新刀 → 拉紧确认 → 刀盘退出。

主轴运动控制器负责 Z 轴升降、定向和拉刀机构动作，PLC 负责刀盘索引请求、支承位置监督及握手。ShuttleInCmd 和 ShuttleOutCmd 是刀盘移入/移出请求，ShuttleAtSpindle 表示刀盘已到达主轴位置，ShuttleOut 表示刀盘已退出工作区。IndexExecute 是等待接收期间保持的请求电平，CarouselBusy 表示刀盘控制器接收并执行索引，IndexAbort 仅在锁存故障时请求中止。SpindleClamped 表示拉刀机构已拉紧，SpindleReleased 表示拉刀机构已释放。ZAtChangeHeight 表示主轴处于换刀高度，ZClear 表示主轴已上升离开刀盘区域。OldPocketLoaded 表示旧刀已存入刀盘旧位，NewPocketLoaded 表示新刀已装入刀盘新位。

## R03 初值与扫描语义

新实例从等待阶段开始，故障码和计数为零。公开 HMI 码固定为：等待 0、主轴定向 10、刀盘移入 20、释放拉刀 30、主轴上升 40、请求索引 50、目标确认 60、主轴下降 70、拉紧确认 80、刀盘退出 100、完成 90、锁存故障 999。91 为保留拒收码，本任务不得主动进入，RejectCount 保持零。

每次调用最多推进一个正常工序，所有动作和状态输出反映本次调用结束时的阶段。新进入工序的调用不计入该工序后续等待时间；从下一次调用累计 CycleMs。等待、完成和故障没有工序超时。内部变量名称、计时和边沿存储方式不属于公开接口。

## R04 新周期启动与转移状态

只在等待阶段接受新的 StartCmd 上升沿，同时要求 AutoMode、SpindleStopped、ZAtChangeHeight、ShuttleOut、SpindleClamped、SpindleToolPresent 成立，CurrentPocket 等于 1，OldPocketLoaded 不成立，NewPocketLoaded 成立，CarouselBusy 不成立。全局故障仍优先。未满足条件的启动不排队，持续按住不重复触发；在故障或恢复中按住的启动也必须释放后再按才能开始。

接受周期时记住“未转移”状态，周期内不跟随选择输入变化。该状态在拉紧确认阶段新刀拉紧确认后更新为“已转移”。

## R05 工序时限与正常推进

主轴定向、刀盘移入、释放拉刀、主轴上升、请求索引、目标确认、主轴下降、拉紧确认、刀盘退出各允许等待 3000 ms，超时代码依次为 110、120、130、140、150、160、170、180、200。累计到达或超过时限且没有该阶段正常完成反馈时锁存超时；正常反馈恰在时限调用到达时先接受反馈。不同工序不串算时间，全局故障先于正常反馈和超时。

主轴定向阶段收到 SpindleOriented 确认后进入刀盘移入。刀盘移入阶段收到 ShuttleAtSpindle 确认后进入释放拉刀。释放拉刀阶段收到 SpindleReleased 确认后进入主轴上升。主轴上升阶段同时满足 ZClear、SpindleToolPresent 不成立、OldPocketLoaded 成立时进入请求索引。请求索引阶段收到 CarouselBusy 确认后进入目标确认。目标确认阶段同时满足 CarouselBusy 不成立、CurrentPocket 等于 2、NewPocketLoaded 成立时进入主轴下降。主轴下降阶段同时满足 ZAtChangeHeight、SpindleToolPresent 成立时进入拉紧确认。拉紧确认阶段收到 SpindleClamped 确认后进入刀盘退出，同时更新“已转移”状态。刀盘退出阶段同时满足 ShuttleOut 和“已转移”状态成立时进入完成。完成阶段收到 CycleAck 确认后回等待，GoodCount 只在进入完成时增加一次，持续完成不得重复增加。确认调用不同时接受新周期。计数不因确认或故障复位清零。

## R06 工艺指令与输出

TargetPocket 始终为 2。NewToolConfirmed 仅在完成阶段为真。

OrientCmd 仅在主轴定向至刀盘退出阶段（10-100）且 SpindleStopped 为真时请求。ShuttleInCmd 仅在刀盘移入至拉紧确认阶段（20-80）为真。ShuttleOutCmd 仅在刀盘退出阶段且 ZAtChangeHeight、SpindleClamped、SpindleToolPresent 为真、CarouselBusy 为假时请求。ToolReleaseCmd 仅在释放拉刀至主轴下降阶段（30-70）且 ShuttleAtSpindle、SpindleStopped、SpindleOriented 为真时请求。ToolClampCmd 仅在拉紧确认阶段且 ZAtChangeHeight、SpindleToolPresent 为真时请求。ZUpCmd 仅在主轴上升阶段且 ShuttleAtSpindle、SpindleReleased 为真、CarouselBusy 为假时请求。ZDownCmd 仅在主轴下降阶段且 ShuttleAtSpindle、SpindleReleased 为真、CarouselBusy 为假、CurrentPocket 等于 2 时请求。IndexExecute 仅在请求索引阶段且 ZClear、ShuttleAtSpindle、SpindleReleased 为真、SpindleToolPresent 为假时请求。IndexAbort 仅在锁存故障时为真。未要求的 BOOL 动作每次都写 FALSE，不能保留旧命令。

## R07 全局诊断顺序

若调用开始时还未处于锁存故障，按调用开始时的阶段和当前采样输入依次检查，第一项成立即锁存，当前扫描不再正常推进：

1. SafetyOK 为假：1。
2. 周期工序执行中 StopCmd 为真：2；等待或完成不触发此项。
3. 周期工序执行中 AutoMode 为假：3；等待或完成不触发此项。
4. CycleMs 小于等于 0 或大于 100：4。
5. AirOK 为假：5。
6. MagazineAlarm 为真：6。
7. ShuttleOut 与 ShuttleAtSpindle 同时为真，或 ZAtChangeHeight 与 ZClear 同时为真，或 SpindleClamped 与 SpindleReleased 同时为真：10。
8. 周期工序执行中 SpindleStopped 为假：11；等待或完成不触发此项。
9. 刀盘移入至刀盘退出阶段（20-100）SpindleOriented 为假：12。
10. 释放拉刀至拉紧确认阶段（30-80）ShuttleAtSpindle 为假：13。
11. 主轴上升至主轴下降阶段（40-70）SpindleReleased 为假：14。
12. 请求索引或目标确认阶段（50-60）ZClear 为假或 SpindleToolPresent 为真：15。
13. 刀盘移入、释放拉刀、拉紧确认或刀盘退出阶段（20,30,80,100）ZAtChangeHeight 为假：16。
14. 主轴定向、刀盘移入、释放拉刀、拉紧确认或刀盘退出阶段（10,20,30,80,100）SpindleToolPresent 为假：17。
15. 主轴定向、刀盘移入或刀盘退出阶段（10,20,100）SpindleClamped 为假：18。
16. 主轴下降、拉紧确认或刀盘退出阶段（70,80,100）CurrentPocket 不等于 2：19。
17. 目标确认或主轴下降阶段（60,70）NewPocketLoaded 为假：20。
18. 非请求索引、目标确认或故障阶段 CarouselBusy 为真：21。
19. 请求索引或目标确认阶段（50,60）OldPocketLoaded 为假：22。

## R08 故障保持与外部恢复

只在调用开始已经处于锁存故障时接受人工复位。ResetCmd 必须成立，并且以下条件必须全部按所列逻辑满足：（SafetyOK成立，并且AirOK成立，并且MagazineAlarm不成立，并且SpindleStopped成立，并且ZAtChangeHeight成立，并且ZClear不成立，并且ShuttleOut成立，并且ShuttleAtSpindle不成立，并且SpindleClamped成立，并且SpindleReleased不成立，并且SpindleToolPresent成立，并且CarouselBusy不成立）。满足时清除故障码，返回 旧刀在主轴且对应空刀位可用（HMI 0）。不额外增加其他输入条件；条件不满足则保持原故障。

有效复位将本周期的事件历史恢复为尚未发生，本批计量值和进度记录恢复为零；累计 GoodCount、RejectCount 保留。本次恢复调用不再处理正常工序或新启动，启动沿仍被观察并消耗。后续非故障调用重新按全局诊断规则检查，非法周期或测量输入不因前次成功恢复而永久豁免。

## R09 状态、数值和互锁约定

Busy 只表示上述九个周期工序；CycleDone 只在完成；Fault 只在锁存故障；FaultCode 在无故障时为零。StateCode、计数及全部输出每次完整更新。

DINT 按有符号 32 位模运算。CycleMs 单位毫秒；其正常合法范围及非法时的诊断按 R07，故障恢复仅按 R08。持续工艺中，只有明确列出的等待上限才导致超时；没有终止反馈时不得给持续运行阶段添加额外总时限。外部反馈不假设必然最终到达。

## R98 扫描与边界的共同约定

新实例从等待阶段开始，故障码、累计计数和本批数值记录为零，本周期事件历史均为尚未发生。每个调用只使用一次采样输入。开始时已故障则只处理所列恢复条件；否则先按故障列表的先后顺序锁存第一个全局诊断，命中时不再正常推进。未发生全局故障才处理正常工艺，正常完成反馈或已规定的质量判定优先于同阶段等待超时；一调用最多接受一个工艺阶段规则。

各项时限在累计等待达到或超过门槛时成立，恰好相等也属于到期；不能把“超过”理解为必须再多等一个扫描。进入阶段的扫描不计入新阶段等待，从下一调用开始累加 CycleMs；没有阶段变化的事件确认不清等待时间。各阶段不得串用计时。所有输出在调用末尾按已接受事件和同一采样输入完整更新。

每个扫描都观察启动沿，包括故障和恢复扫描。未被接受的启动不排队，保持按下不能在恢复后自行开始。新故障不能在同一扫描被复位；完成交接和新启动也不能合并为同一调用。累计合格/拒收计数仅在相应完成阶段被新进入时加一，交接及人工复位不清零。REAL 阈值按 binary32 最近偶数舍入解释，DINT 运算遵循有符号32位模语义。
