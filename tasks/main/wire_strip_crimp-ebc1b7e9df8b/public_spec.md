# 卷带端子剥线压接单元：公开工艺需求

## R01 交付与接口

编写 IEC 61131-3 ST 功能块 DUT。仅提交完整 ST，注释使用 (* ... *)，不包含 PROGRAM、CONFIGURATION、内联 C 或厂商专有语法。内部变量、辅助块、阶段表示和存储布局自由，标识符不得与 IEC 类型、内置函数产生大小写不敏感重名。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、GripOpen、GripClosed、BladeOpen、BladeClosed、CarriageHome、AtStripEnd、AtCrimp、SlugClear、TerminalReady、PressHome、PressDone、PressReady、PressAlarm、AirOK。DINT 输入 CycleMs，单位 ms。REAL 输入 StripLengthMm、CrimpHeightMm、PeakForceN。

DINT 输出：StateCode、FaultCode、GoodCount、RejectCount。BOOL 输出：Busy、CycleDone、Fault、GripCloseCmd、GripOpenCmd、BladeCloseCmd、BladeOpenCmd、StripPullCmd、SlugBlowCmd、TransferCmd、CrimpExecute、PressAck、CarriageReturnCmd、AbortCmd、QualityOK、QualityNOK。

## R02 设备分工与工艺概览

专用运动控制器负责夹线、剥线刀切入、轴向拉脱、吹废皮、转移、压接及内部闭环保护，PLC 负责工序监督、质量判定及请求/应答握手。SafetyOK 来自独立保护系统，本任务不实现安全控制器。机械保持、独立联锁及实体安全由外部系统承担，本任务只评价规定的接口轨迹。

工艺流程为：线端定位且压机上位 → 夹持导线 → 闭合剥线刀切入绝缘层 → 轴向拉脱绝缘并检查剥长 → 打开刀片释放废皮 → 吹走废皮再决定是否允许压接 → 裸线端转移至端子筒 → 单次压接及新结果判定 → 确认并清除压接结果 → 压机与刀片净空后返回导线 → 松开夹线并分流 → 完成（合格或拒收）。

## R03 初值与扫描语义

新实例从等待阶段（阶段 0）开始，故障码和计数为零。公开 HMI 码固定为：等待 0、夹持导线 10、闭合剥线刀 20、拉脱绝缘 30、打开刀片 40、吹废皮 45、转移裸线 50、压接判定 60、确认清除结果 65、净空返回 70、松夹分流 80、合格完成 90、拒收完成 91、锁存故障 999。未列出的保留完成阶段不得凭空进入。

每次调用最多推进一个正常工序，所有动作和状态输出反映本次调用结束时的阶段。新进入工序的调用不计入该工序后续等待时间；从下一次调用累计 CycleMs。等待、完成和故障没有工序超时。内部变量名称、计时和边沿存储方式不属于公开接口。

## R04 新周期启动

只在等待阶段（阶段 0）接受新的 StartCmd 上升沿，同时要求 AutoMode、WorkpiecePresent、GripOpen、BladeOpen、CarriageHome、PressHome、TerminalReady 成立，且 PressDone 不成立。全局故障仍优先。未满足条件的启动不排队，持续按住不重复触发；在故障或恢复中按住的启动也必须释放后再按才能开始。

接受启动时，记录“剥线合格”标志为假，“压接合格”标志为假。

## R05 工序推进与质量判定

**夹持导线（阶段 10）**：收到 GripClosed 确认后进入闭合剥线刀阶段。等待达到或超过 3000 ms 锁存故障码 110。

**闭合剥线刀（阶段 20）**：收到 BladeClosed 确认后进入拉脱绝缘阶段。等待达到或超过 3000 ms 锁存故障码 120。

**拉脱绝缘（阶段 30）**：收到 AtStripEnd 确认后进入打开刀片阶段。若此时 StripLengthMm 在 4.8 至 5.2 mm 之间（含边界），记录“剥线合格”标志为真；否则保持为假。等待达到或超过 3000 ms 锁存故障码 130。

**打开刀片（阶段 40）**：收到 BladeOpen 确认后进入吹废皮阶段。等待达到或超过 3000 ms 锁存故障码 140。

**吹废皮（阶段 45）**：需等待至少 200 ms 且 SlugClear 成立。若“剥线合格”标志为真，进入转移裸线阶段（阶段 50）；若“剥线合格”标志为假，直接进入净空返回阶段（阶段 70）。等待达到或超过 3000 ms 锁存故障码 145。

**转移裸线（阶段 50）**：收到 AtCrimp 确认后进入压接判定阶段。等待达到或超过 3000 ms 锁存故障码 150。

**压接判定（阶段 60）**：收到 PressDone 且 PressHome 确认后进入确认清除结果阶段。若此时 CrimpHeightMm 在 1.2 至 1.3 mm 之间（含边界）且 PeakForceN 在 800.0 至 1400.0 N 之间（含边界），记录“压接合格”标志为真；否则保持为假。等待达到或超过 3000 ms 锁存故障码 160。

**确认清除结果（阶段 65）**：当 PressDone 不成立时，进入净空返回阶段。等待达到或超过 3000 ms 锁存故障码 165。

**净空返回（阶段 70）**：收到 CarriageHome 确认后进入松夹分流阶段。等待达到或超过 3000 ms 锁存故障码 170。

**松夹分流（阶段 80）**：收到 GripOpen 确认后，若“剥线合格”和“压接合格”标志均为真，进入合格完成阶段（90）；否则进入拒收完成阶段（91）。等待达到或超过 3000 ms 锁存故障码 180。

**完成交接**：合格完成（90）和拒收完成（91）均需 CycleAck 且 WorkpiecePresent 为假才回等待阶段。进入合格完成时 GoodCount 增加一次，进入拒收完成时 RejectCount 增加一次。计数不因确认或故障复位清零。

## R06 动作与状态输出

GripCloseCmd 在夹持导线至净空返回阶段（10-70）为真，其他情况撤销。
GripOpenCmd 仅在松夹分流阶段（80）且 CarriageHome、BladeOpen、PressHome 均成立时请求，其他情况撤销。
BladeCloseCmd 仅在闭合剥线刀和拉脱绝缘阶段（20、30）且 GripClosed、PressHome 成立时请求，其他情况撤销。
BladeOpenCmd 在打开刀片至松夹分流阶段（40-80）为真，其他情况撤销。
StripPullCmd 仅在拉脱绝缘阶段（30）且 BladeClosed、GripClosed、PressHome 成立时请求，其他情况撤销。
SlugBlowCmd 仅在吹废皮阶段（45）且 BladeOpen、PressHome 成立时请求，其他情况撤销。
TransferCmd 仅在转移裸线阶段（50）且“剥线合格”标志为真、SlugClear、BladeOpen、GripClosed、PressHome 成立时请求，其他情况撤销。
CrimpExecute 仅在压接判定阶段（60）且“剥线合格”标志为真、SlugClear、BladeOpen、GripClosed、AtCrimp、TerminalReady 成立时请求，其他情况撤销。
PressAck 仅在确认清除结果阶段（65）且 PressHome 成立时请求，其他情况撤销。
CarriageReturnCmd 仅在净空返回阶段（70）且 BladeOpen、PressHome 成立时请求，其他情况撤销。
AbortCmd 仅在锁存故障时为真，其他情况撤销。
QualityOK 仅在合格完成阶段为真；QualityNOK 仅在拒收完成阶段为真。

Busy 表示处于上述已列明的加工工序（10-80）；CycleDone 仅在完成阶段（90、91）；Fault 仅在锁存故障（999）；FaultCode 在无故障时为零。StateCode、计数及全部输出每次完整更新。

## R07 全局诊断顺序

若调用开始时还未处于锁存故障，按调用开始时的阶段和当前采样输入依次检查，第一项成立即锁存，当前扫描不再正常推进：

1. SafetyOK 为假：1。
2. 周期工序执行中 StopCmd 为真：2；等待或完成不触发此项。
3. 周期工序执行中 AutoMode 为假：3；等待或完成不触发此项。
4. CycleMs 小于等于 0 或大于 100 ms：4。
5. StripLengthMm 为 NaN 或正负无穷：900。
6. CrimpHeightMm 为 NaN 或正负无穷：901。
7. PeakForceN 为 NaN 或正负无穷：902。
8. AirOK 为假、PressReady 为假或 PressAlarm 为真：5。
9. GripOpen 与 GripClosed 同时为真，或 BladeOpen 与 BladeClosed 同时为真：10。
10. CarriageHome 与 AtStripEnd/AtCrimp 同时为真，或 AtStripEnd 与 AtCrimp 同时为真：11。
11. 在闭合剥线刀至净空返回阶段（20-70）GripClosed 为假：12。
12. 在夹持导线至净空返回阶段（10-70）WorkpiecePresent 为假：13。
13. 在阶段 10, 20, 30, 40, 45, 50, 65, 70, 80, 90, 91 期间 PressHome 为假：14。
14. 在吹废皮至松夹分流阶段（45-80）BladeOpen 为假：15。
15. 在拉脱绝缘阶段（30）BladeClosed 为假：16。
16. 在转移裸线或压接判定阶段（50、60）TerminalReady 为假或 SlugClear 为假：17。
17. 在压接判定阶段（60）AtCrimp 为假：18。
18. 在夹持导线至吹废皮阶段（10-45）PressDone 为真：19。
19. StripLengthMm 小于 0.0、CrimpHeightMm 小于 0.0、PeakForceN 小于 0.0 或 PeakForceN 大于 2000.0：20。

## R08 故障保持与外部恢复

只在调用开始已经处于锁存故障时接受人工复位。ResetCmd 必须成立，并且以下条件必须全部按所列逻辑满足：（（SafetyOK成立，并且AirOK成立，并且PressReady成立，并且PressAlarm不成立，并且PressHome成立，并且PressDone不成立，并且GripOpen成立，并且GripClosed不成立，并且BladeOpen成立，并且BladeClosed不成立，并且CarriageHome成立，并且AtStripEnd不成立，并且AtCrimp不成立），并且StripLengthMm为有限 binary32 数，并且CrimpHeightMm为有限 binary32 数，并且PeakForceN为有限 binary32 数）。满足时清除故障码，返回 线端定位且压机上位（HMI 0）。不额外增加其他输入条件；条件不满足则保持原故障。

有效复位将本周期的事件历史恢复为尚未发生，本批计量值和进度记录恢复为零；累计 GoodCount、RejectCount 保留。本次恢复调用不再处理正常工序或新启动，启动沿仍被观察并消耗。后续非故障调用重新按全局诊断规则检查，非法周期或测量输入不因前次成功恢复而永久豁免。

## R09 数值与时间语义

REAL 使用 IEEE 754 binary32，按最近值、偶数舍入；包含 NaN、正负无穷、正负零及次正规数，不用 LREAL 或快速浮点替代。DINT 按有符号 32 位模运算。CycleMs 单位毫秒。持续工艺中，只有明确列出的等待上限才导致超时；没有终止反馈时不得给持续运行阶段添加额外总时限。外部反馈不假设必然最终到达。

## R98 扫描与边界的共同约定

新实例从等待阶段开始，故障码、累计计数和本批数值记录为零，本周期事件历史均为尚未发生。每个调用只使用一次采样输入。开始时已故障则只处理所列恢复条件；否则先按故障列表的先后顺序锁存第一个全局诊断，命中时不再正常推进。未发生全局故障才处理正常工艺，正常完成反馈或已规定的质量判定优先于同阶段等待超时；一调用最多接受一个工艺阶段规则。

各项时限在累计等待达到或超过门槛时成立，恰好相等也属于到期；不能把“超过”理解为必须再多等一个扫描。进入阶段的扫描不计入新阶段等待，从下一调用开始累加 CycleMs；没有阶段变化的事件确认不清等待时间。各阶段不得串用计时。所有输出在调用末尾按已接受事件和同一采样输入完整更新。

每个扫描都观察启动沿，包括故障和恢复扫描。未被接受的启动不排队，保持按下不能在恢复后自行开始。新故障不能在同一扫描被复位；完成交接和新启动也不能合并为同一调用。累计合格/拒收计数仅在相应完成阶段被新进入时加一，交接及人工复位不清零。REAL 阈值按 binary32 最近偶数舍入解释，DINT 运算遵循有符号32位模语义。
