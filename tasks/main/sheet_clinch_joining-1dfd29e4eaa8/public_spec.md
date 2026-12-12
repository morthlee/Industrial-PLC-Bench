# 搭接薄板无铆钉压铆单元：公开工艺需求

## R01 交付与接口

编写 IEC 61131-3 ST 功能块 DUT。仅提交完整 ST，注释使用 (* ... *)，不包含 PROGRAM、CONFIGURATION、内联 C 或厂商专有函数。内部变量、辅助块、阶段表示和存储布局自由，标识符不得与 IEC 类型、内置函数产生大小写不敏感重名。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、NestOpen、NestClosed、StackOK、HolderUp、HolderDown、PunchHome、AtContact、GaugeHome、GaugeSeated、GaugeDone、DriveReady、DriveAlarm。DINT 输入 CycleMs，单位 ms。REAL 输入 PunchDepthMm（mm）、ForceKN（kN）、ResidualBottomMm（mm）。

DINT 输出：StateCode、FaultCode、GoodCount、RejectCount。BOOL 输出：Busy、CycleDone、Fault、LockNestCmd、UnlockNestCmd、HolderDownCmd、HolderUpCmd、ApproachCmd、DrawCmd、UpsetCmd、UnloadCmd、PunchRetractCmd、GaugeInsertCmd、GaugeMeasureCmd、GaugeRetractCmd、AbortCmd、QualityOK、QualityNOK。

## R02 设备分工与工艺

工艺顺序为：板层夹紧/压料 → 拉深 → 底部镦粗横向流动形成互锁 → 卸载及压料脱模 → 测残余底厚 → 分流。不使用铆钉或焊接。

SafetyOK 是外部独立保护系统许可；监督动作请求不等于执行器真实动作反馈。机械保持、独立联锁、驱动内部闭环及化学/热力过程的实体安全由外部系统承担。本任务只评价规定的接口轨迹，不表示现场安全认证。

## R03 扫描语义与事件历史

新实例从阶段 0 开始，故障码、累计 GoodCount/RejectCount 为 0。每扫描观察 StartCmd，包括故障及恢复扫描；仅由本扫描为真、上一扫描为假识别新启动沿。未接受的启动沿不排队。

调用开始已经处于 999 时，仅按 R06 处理恢复，不再处理正常工序或本扫描新诊断。否则先按 R05 顺序检查全局诊断；命中首项则锁存故障并停止本扫描正常推进。没有全局诊断时，按 R04 只选择开始阶段的第一条满足项；每扫描最多接受一个阶段规则，不能跨越多个工序。

当前阶段累计等待时间在进入该阶段的扫描末尾为 0；从下一扫描开始加上本扫描 CycleMs。保持同一阶段时继续累计，即使接受了更新历史但不改变阶段的事件，也不能重新计时。改变阶段则重新从 0 开始。等待/完成/故障没有明文时限时，其内部计时表示不受约束。条件及同时更新的事件记录均取更新前的值；输出按本扫描处理后的阶段、记录、故障与同一输入计算。

工艺过程中需保持三个可观察事件历史，用于后续工序判定与分流：
1. **拉深段力采集确认**：在拉深阶段（阶段 30）首次检测到 PunchDepthMm 在 1.0 至 2.0 mm 范围内时置位，表示已采集拉深段力数据。新实例或故障恢复后复位为不成立。
2. **镦粗成形确认**：在镦粗阶段（阶段 40）满足成形条件时置位，表示材料横向流动形成互锁。新实例或故障恢复后复位为不成立。
3. **质量合格确认**：在检测阶段（阶段 65）满足全部合格条件时置位，表示该工件质量合格。新实例或故障恢复后复位为不成立。

## R04 工序流程与时限

公开 HMI 阶段码固定为：0（准备完毕）、10（定位锁紧）、15（压料）、20（冲头接近）、30（拉深）、40（镦粗）、45（卸载）、50（脱模）、55（释放压料）、60（测头进入）、65（检测判定）、70（测头退出）、80（解锁分流）、90（合格完成）、91（不合格隔离）、999（锁存故障）。91 为本工艺的拒收完成码，按已规定的质量分流进入；首次进入时 RejectCount 增加一次，完成保持期间不重复计数。

**阶段 0：准备完毕**
仅在 AutoMode、StartCmd 上升沿、WorkpiecePresent、StackOK、NestOpen、HolderUp、PunchHome、GaugeHome 成立且 GaugeDone 不成立时，接受启动并进入阶段 10。同时复位上述三个事件历史为不成立。

**阶段 10：定位并锁住搭接板层**
收到 NestClosed 确认后进入阶段 15。等待 NestClosed 达到或超过 5000 ms 锁存故障码 110。

**阶段 15：压料器压住板层**
收到 HolderDown 确认后进入阶段 20。等待 HolderDown 达到或超过 5000 ms 锁存故障码 115。

**阶段 20：冲头接近板层**
收到 AtContact 确认后进入阶段 30。等待 AtContact 达到或超过 5000 ms 锁存故障码 120。

**阶段 30：板层压入凹模并采集拉深段力**
若 PunchDepthMm ≥ 2.5 mm，进入阶段 40。若 PunchDepthMm 在 1.0 至 2.0 mm 之间且拉深段力采集确认尚未置位，则置位该确认并保持阶段 30。等待达到或超过 5000 ms 锁存故障码 130。

**阶段 40：底部镦粗及材料横向流动形成互锁**
若 PunchDepthMm ≥ 3.5 mm、拉深段力采集确认已置位、ForceKN 在 20.0 至 40.0 kN 之间，则置位镦粗成形确认并进入阶段 45。若 PunchDepthMm ≥ 3.5 mm 但上述完整条件不满足，仍进入阶段 45（不置位成形确认）。等待达到或超过 5000 ms 锁存故障码 140。

**阶段 45：保持压料并卸除冲头载荷**
若 ForceKN ≤ 1.0 kN，进入阶段 50。等待达到或超过 5000 ms 锁存故障码 145。

**阶段 50：压料器保持板层，冲头脱模退出**
收到 PunchHome 确认后进入阶段 55。等待达到或超过 5000 ms 锁存故障码 150。

**阶段 55：冲头净空后释放压料器**
收到 HolderUp 确认后进入阶段 60。等待达到或超过 5000 ms 锁存故障码 155。

**阶段 60：残余底厚测头进入**
若 GaugeSeated 成立且 GaugeDone 不成立，进入阶段 65。等待达到或超过 5000 ms 锁存故障码 160。

**阶段 65：残余底厚及成形过程判定**
若 GaugeDone 成立、ResidualBottomMm 在 0.45 至 0.55 mm 之间、镦粗成形确认已置位、拉深段力采集确认已置位，则置位质量合格确认并进入阶段 70。若仅 GaugeDone 成立但其他条件不满足，仍进入阶段 70（不置位质量合格确认）。等待达到或超过 5000 ms 锁存故障码 165。

**阶段 70：退出检测测头并清除结果**
若 GaugeHome 成立且 GaugeDone 不成立，进入阶段 80。等待达到或超过 5000 ms 锁存故障码 170。

**阶段 80：解锁并分流接头**
若 NestOpen 成立且质量合格确认已置位，进入阶段 90。若 NestOpen 成立但质量合格确认未置位，进入阶段 91。等待达到或超过 5000 ms 锁存故障码 180。

**阶段 90：压铆过程和底厚合格**
若 CycleAck 成立且 WorkpiecePresent 不成立，进入阶段 0。进入阶段 90 时 GoodCount 增加一次。

**阶段 91：压铆接头不合格隔离**
若 CycleAck 成立且 WorkpiecePresent 不成立，进入阶段 0。进入阶段 91 时 RejectCount 增加一次。

未满足本阶段任何规则时保持阶段和已有事件记录。规则顺序具有优先级；正常反馈与时限恰在同一扫描成立时，严格按上述排列处理。故障、完成交接及恢复不清累计计数。

## R05 全局诊断优先级

若调用开始时还未处于锁存故障，按调用开始时的阶段和当前采样输入依次检查，第一项成立即锁存，当前扫描不再正常推进：

1. SafetyOK 为假：1。
2. StopCmd 为真且当前阶段不属于 {0, 90, 91}：2。
3. AutoMode 为假且当前阶段不属于 {0, 90, 91}：3。
4. CycleMs ≤ 0 或 CycleMs > 100：4。
5. PunchDepthMm 为 NaN 或正负无穷：900。
6. ForceKN 为 NaN 或正负无穷：901。
7. ResidualBottomMm 为 NaN 或正负无穷：902。
8. DriveReady 为假或 DriveAlarm 为真：5。
9. NestOpen 与 NestClosed 同时为真，或 HolderUp 与 HolderDown 同时为真，或 PunchHome 与 AtContact 同时为真，或 GaugeHome 与 GaugeSeated 同时为真：10。
10. 当前阶段属于 {15, 20, 30, 40, 45, 50, 55, 60, 65, 70} 且 NestClosed 为假：11。
11. 当前阶段属于 {10, 15, 20, 30, 40, 45, 50, 55, 60, 65, 70} 且 WorkpiecePresent 为假：12。
12. 当前阶段属于 {10, 15, 20, 30, 40} 且 StackOK 为假：13。
13. 当前阶段属于 {20, 30, 40, 45, 50} 且 HolderDown 为假：14。
14. 当前阶段属于 {10, 15, 20, 30, 40, 45, 50, 55} 且 GaugeHome 为假：15。
15. 当前阶段属于 {10, 15, 55, 60, 65, 70, 80, 90, 91} 且 PunchHome 为假：16。
16. 当前阶段属于 {60, 65, 70, 80, 90, 91} 且 HolderUp 为假：17。
17. 当前阶段属于 {10, 15, 20, 30, 40, 45, 50, 55, 60} 且 GaugeDone 为真：18。
18. 当前阶段等于 65 且 GaugeSeated 为假：19。
19. PunchDepthMm < 0.0 或 PunchDepthMm > 3.7 或 ForceKN < 0.0 或 ForceKN > 50.0 或 ResidualBottomMm < 0.0：20。
20. 当前阶段等于 30 且 PunchDepthMm 在 1.0 至 2.0 之间且 (ForceKN < 3.0 或 ForceKN > 12.0)：21。
21. 当前阶段属于 {50, 55, 60, 65, 70, 80} 且 ForceKN > 1.0：22。

诊断取调用开始阶段，不以正常推进后的阶段补报同扫描新诊断。已锁存首故障不被后续输入覆盖；新故障不能被同扫描 ResetCmd 清除。未标阶段限制的诊断也适用于等待或完成阶段。

## R06 故障保持与外部恢复

只在调用开始已经处于锁存故障时接受人工复位。ResetCmd 必须成立，并且以下条件必须全部按所列逻辑满足：（（SafetyOK成立，并且DriveReady成立，并且DriveAlarm不成立，并且NestOpen成立，并且NestClosed不成立，并且HolderUp成立，并且HolderDown不成立，并且PunchHome成立，并且AtContact不成立，并且GaugeHome成立，并且GaugeSeated不成立，并且GaugeDone不成立，并且ForceKN不大于1.0），并且PunchDepthMm为有限 binary32 数，并且ForceKN为有限 binary32 数，并且ResidualBottomMm为有限 binary32 数）。满足时清除故障码，返回 搭接板层准备完毕（HMI 0）。不额外增加其他输入条件；条件不满足则保持原故障。

有效复位将本周期的事件历史恢复为尚未发生，本批计量值和进度记录恢复为零；累计 GoodCount、RejectCount 保留。本次恢复调用不再处理正常工序或新启动，启动沿仍被观察并消耗。后续非故障调用重新按全局诊断规则检查，非法周期或测量输入不因前次成功恢复而永久豁免。

## R07 动作与状态输出

StateCode 每扫描取当前工艺阶段码。Busy 只在阶段不属于 {0, 90, 91, 999} 时为真。CycleDone 只在阶段属于 {90, 91} 时为真。Fault 只在阶段等于 999 时为真。FaultCode 在无故障时为零。GoodCount、RejectCount 每扫描取当前累计值。

LockNestCmd 在阶段属于 {10, 15, 20, 30, 40, 45, 50, 55, 60, 65, 70} 时为真，其他情况撤销。

UnlockNestCmd 仅在阶段等于 80 且 PunchHome、HolderUp、GaugeHome 均成立时请求，其他情况撤销。

HolderDownCmd 在阶段属于 {15, 20, 30, 40, 45, 50} 时为真，其他情况撤销。

HolderUpCmd 仅在阶段等于 55 且 PunchHome 成立且 ForceKN ≤ 1.0 kN 时请求，其他情况撤销。

ApproachCmd 仅在阶段等于 20 且 NestClosed、HolderDown、GaugeHome 均成立时请求，其他情况撤销。

DrawCmd 仅在阶段等于 30 且 NestClosed、HolderDown、GaugeHome、StackOK 均成立时请求，其他情况撤销。

UpsetCmd 仅在阶段等于 40 且 NestClosed、HolderDown、GaugeHome、StackOK 均成立时请求，其他情况撤销。

UnloadCmd 仅在阶段等于 45 且 HolderDown 成立时请求，其他情况撤销。

PunchRetractCmd 仅在阶段等于 50 且 ForceKN ≤ 1.0 kN、HolderDown、GaugeHome 均成立时请求，其他情况撤销。

GaugeInsertCmd 仅在阶段等于 60 且 PunchHome、HolderUp、NestClosed 均成立时请求，其他情况撤销。

GaugeMeasureCmd 仅在阶段等于 65 且 GaugeSeated、PunchHome、HolderUp 均成立时请求，其他情况撤销。

GaugeRetractCmd 仅在阶段等于 70 且 PunchHome、HolderUp 均成立时请求，其他情况撤销。

AbortCmd 仅在锁存故障时为真。

QualityOK 仅在阶段等于 90 时为真。QualityNOK 仅在阶段等于 91 时为真。

未要求的 BOOL 动作每次都写 FALSE，不能保留旧命令。

## R08 数值与时间语义

REAL 使用 IEEE 754 binary32，按最近值、偶数舍入；比较中的十进制常量也先舍入为 binary32。包含 NaN、正负无穷、正负零及次正规数，不用 LREAL 或快速浮点替代。DINT 按有符号 32 位模运算。CycleMs 单位毫秒；其正常合法范围及非法时的诊断按 R05，故障恢复仅按 R06。

持续工艺中，只有明确列出的等待上限才导致超时；没有终止反馈时不得给持续运行阶段添加额外总时限。外部反馈不假设必然最终到达。

## R98 扫描与边界的共同约定

新实例从等待阶段开始，故障码、累计计数和本批数值记录为零，本周期事件历史均为尚未发生。每个调用只使用一次采样输入。开始时已故障则只处理所列恢复条件；否则先按故障列表的先后顺序锁存第一个全局诊断，命中时不再正常推进。未发生全局故障才处理正常工艺，正常完成反馈或已规定的质量判定优先于同阶段等待超时；一调用最多接受一个工艺阶段规则。

各项时限在累计等待达到或超过门槛时成立，恰好相等也属于到期；不能把“超过”理解为必须再多等一个扫描。进入阶段的扫描不计入新阶段等待，从下一调用开始累加 CycleMs；没有阶段变化的事件确认不清等待时间。各阶段不得串用计时。所有输出在调用末尾按已接受事件和同一采样输入完整更新。

每个扫描都观察启动沿，包括故障和恢复扫描。未被接受的启动不排队，保持按下不能在恢复后自行开始。新故障不能在同一扫描被复位；完成交接和新启动也不能合并为同一调用。累计合格/拒收计数仅在相应完成阶段被新进入时加一，交接及人工复位不清零。REAL 阈值按 binary32 最近偶数舍入解释，DINT 运算遵循有符号32位模语义。
