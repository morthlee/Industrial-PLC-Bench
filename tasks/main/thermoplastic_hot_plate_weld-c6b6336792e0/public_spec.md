## R01 交付与接口

编写 IEC 61131-3 ST 功能块 DUT。仅提交完整 ST，注释使用 (* ... *)，不包含 PROGRAM、CONFIGURATION、内联 C 或厂商专有语法。内部变量、辅助块、阶段表示和存储布局自由，标识符不得与 IEC 类型、内置函数产生大小写不敏感重名。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、AirOK、LowerClamped、LowerOpen、UpperHeld、UpperReleased、UpperPartPresent、PartsOpen、HeatContact、JoinContact、PlatenParked、PlatenInPosition、DriveReady、DriveAlarm、TemperatureValid、MaterialPairQualified、FacesPrepared。DINT 输入 CycleMs，单位 ms。REAL 输入 PlatenTempC（单位 °C）、ForceN（单位 N）、CollapseMm（单位 mm）。

DINT 输出：StateCode、FaultCode、GoodCount、RejectCount。BOOL 输出：Busy、CycleDone、Fault、LowerClampCmd、LowerReleaseCmd、UpperGripCmd、UpperReleaseCmd、PlatenInCmd、PlatenOutCmd、HeatApproachCmd、HeatHoldCmd、PartsOpenCmd、JoinCmd、ForceHoldCmd、HeaterEnable、MotionAbort、Quarantine、QualityOK、QualityNOK。

## R02 设备分工与工艺背景

本任务描述热塑料壳体热板接触焊接单元。工艺顺序为：装入相容壳体两半并预热 → 上下件分别固定 → 分离净空下插入热板 → 双面接触低压熔融保持 → 同一换板时限内分离焊面、撤出热板并合模 → 持续加压冷却并判定塌陷量 → 释放上件抓持 → 打开工装 → 释放下夹具并分流。熔融后的异常件隔离，未人工移走两件前禁止复位重焊。

SafetyOK 来自外部独立保护系统；监督动作请求不等于执行器真实动作反馈。机械保持、独立联锁、驱动内部闭环及化学/热力过程的实体安全由外部系统承担。本任务只评价规定的接口轨迹，不表示现场安全认证。本需求源自已有工业工程仿真规范，非独立采集的未知现场需求。

## R03 初值、扫描语义与事件历史

新实例从阶段 0 开始，故障码、GoodCount、RejectCount 均为 0。公开 HMI 阶段码固定为：0（等待）、10（夹紧）、20（插板）、30（接触贴合）、35（熔融保持）、40（换板/合模）、50（冷却判定）、60（释放上件）、65（开工装）、80（释放下夹）、90（合格完成）、91（拒收完成）、999（锁存故障）。91 为拒收完成码，不得主动进入其他保留码。

每次调用最多推进一个正常工序，所有动作和状态输出反映本次调用结束时的阶段。新进入工序的调用不计入该工序后续等待时间；从下一次调用累计 CycleMs。等待、完成和故障没有工序超时。内部变量名称、计时和边沿存储方式不属于公开接口。

工艺过程中需记录以下事件历史，新实例或恢复时均初始化为“不成立”：
- 热板接触贴合建立时置位。
- 熔融时间满足时置位。
- 焊面分离完成时置位。
- 热板撤出并回到停放位时置位。
- 合模接触建立时置位。
- 冷却加压时间满足时置位。
- 塌陷量在合格窗口内时置位。
- 塌陷量超出合格窗口时置位。

这些记录在对应工艺事件发生时更新，其余扫描保持。故障恢复时先恢复这些记录的初值（全部不成立），再应用恢复逻辑。

## R04 新周期启动

只在阶段 0 接受新的 StartCmd 上升沿，同时要求 AutoMode、WorkpiecePresent、UpperPartPresent、MaterialPairQualified、FacesPrepared、LowerOpen、UpperReleased、PartsOpen、PlatenParked、TemperatureValid 成立，HeatContact、JoinContact、PlatenInPosition 均不成立，且 PlatenTempC 在 230.0 至 250.0 °C（含边界）之间。全局故障仍优先。未满足条件的启动不排队，持续按住不重复触发；在故障或恢复中按住的启动也必须释放后再按才能开始。接受启动时，所有事件历史重置为“不成立”。

## R05 工序流程与时限

**阶段 10（夹紧）**：收到 LowerClamped 和 UpperHeld 后进入阶段 20。等待达到或超过 5000 ms 锁存故障码 110。

**阶段 20（插板）**：收到 PlatenInPosition 后进入阶段 30。等待达到或超过 5000 ms 锁存故障码 120。

**阶段 30（接触贴合）**：收到 HeatContact 且 ForceN 在 80.0 至 120.0 N（含边界）之间后进入阶段 35，同时置位热板接触贴合建立记录。等待达到或超过 5000 ms 锁存故障码 130。

**阶段 35（熔融保持）**：累计等待达到 2000 ms 后进入阶段 40，同时置位熔融时间满足记录。若累计等待达到 5000 ms 仍未完成，锁存故障码 135。

**阶段 40（换板/合模）**：此阶段包含三个子步骤，按顺序执行：
1. 若焊面分离完成记录不成立且 PartsOpen 成立，则置位焊面分离完成记录，保持阶段 40。
2. 若焊面分离完成记录成立且热板撤出并回到停放位记录不成立，且 PlatenParked 成立、PlatenInPosition 不成立，则置位热板撤出并回到停放位记录，保持阶段 40。
3. 若焊面分离完成记录和热板撤出并回到停放位记录均成立，且 JoinContact 成立、ForceN 在 350.0 至 450.0 N（含边界）之间，则进入阶段 50，同时置位合模接触建立记录。

若累计等待达到 1000 ms 时焊面分离完成记录和热板撤出并回到停放位记录均未完成，锁存故障码 140。若累计等待达到 5000 ms 仍未完成合模，锁存故障码 140。

**阶段 50（冷却判定）**：累计等待达到 3000 ms 后：
- 若 CollapseMm 在 0.4 至 0.7 mm（含边界）之间，进入阶段 60，同时置位冷却加压时间满足记录和塌陷量在合格窗口内记录。
- 若 CollapseMm 不在上述窗口，进入阶段 60，同时置位冷却加压时间满足记录和塌陷量超出合格窗口记录。

若累计等待达到 5000 ms 仍未完成，锁存故障码 150。

**阶段 60（释放上件）**：收到 UpperReleased 且 UpperHeld 不成立后进入阶段 65。等待达到或超过 5000 ms 锁存故障码 160。

**阶段 65（开工装）**：收到 PartsOpen 且 JoinContact 不成立后进入阶段 80。等待达到或超过 5000 ms 锁存故障码 165。

**阶段 80（释放下夹）**：
- 若 LowerOpen 成立且塌陷量超出合格窗口记录成立，进入阶段 91。
- 若 LowerOpen 成立且塌陷量在合格窗口内记录和冷却加压时间满足记录成立、塌陷量超出合格窗口记录不成立，进入阶段 90。

等待达到或超过 5000 ms 锁存故障码 180。

**阶段 90（合格完成）**：需 CycleAck 且 WorkpiecePresent 为假才回阶段 0。GoodCount 只在进入阶段 90 时增加一次，持续完成不得重复增加。

**阶段 91（拒收完成）**：需 CycleAck 且 WorkpiecePresent 为假才回阶段 0。RejectCount 只在进入阶段 91 时增加一次，持续完成不得重复增加。

计数不因确认或故障复位清零。故障、完成交接及恢复不清累计计数。

## R06 全局诊断顺序

若调用开始时还未处于锁存故障，按调用开始时的阶段和当前采样输入依次检查，第一项成立即锁存，当前扫描不再正常推进：

1. SafetyOK 为假：故障码 1。
2. 周期工序执行中（阶段不属于 0、90、91）StopCmd 为真：故障码 2。
3. 周期工序执行中（阶段不属于 0、90、91）AutoMode 为假：故障码 3。
4. CycleMs 小于等于 0 或大于 100：故障码 4。
5. PlatenTempC 为 NaN 或正负无穷：故障码 900。
6. ForceN 为 NaN 或正负无穷：故障码 901。
7. CollapseMm 为 NaN 或正负无穷：故障码 902。
8. AirOK 为假、DriveReady 为假或 DriveAlarm 为真：故障码 5。
9. LowerClamped 与 LowerOpen 同时为真：故障码 6。
10. UpperHeld 与 UpperReleased 同时为真：故障码 7。
11. PlatenParked 与 PlatenInPosition 同时为真：故障码 8。
12. PartsOpen 与 HeatContact 或 JoinContact 同时为真，或 HeatContact 与 JoinContact 同时为真：故障码 9。
13. TemperatureValid 为假、PlatenTempC 小于 0.0 或大于 280.0：故障码 10。
14. ForceN 小于 0.0 或大于 500.0，或 CollapseMm 小于 0.0 或大于 1.0：故障码 11。
15. 阶段属于 10、20、30、35、40、50、60、65 且 WorkpiecePresent 为假：故障码 12。
16. 阶段属于 20、30、35、40、50、60、65 且 LowerClamped 为假：故障码 13。
17. 阶段属于 20、30、35、40、50 且 UpperHeld 为假或 UpperPartPresent 为假：故障码 14。
18. 阶段属于 10、20、30、35 且 MaterialPairQualified 为假或 FacesPrepared 为假：故障码 15。
19. 阶段属于 0、10、50、60、65、80、90、91 且 PlatenParked 为假或 PlatenInPosition 为真：故障码 16。
20. 阶段属于 0、10、20、80、90、91 且 PartsOpen 为假：故障码 17。
21. 阶段属于 30、35 且 PlatenInPosition 为假，或 TemperatureValid 为假，或 PlatenTempC 不在 230.0 至 250.0 °C 之间：故障码 18。
22. 阶段等于 35 且 HeatContact 为假，或 ForceN 不在 80.0 至 120.0 N 之间：故障码 19。
23. 阶段等于 40 且焊面分离完成记录不成立且 PlatenInPosition 为假：故障码 20。
24. 阶段等于 40 且焊面分离完成记录成立、热板撤出并回到停放位记录不成立且 PartsOpen 为假：故障码 21。
25. 阶段等于 40 且热板撤出并回到停放位记录成立且 PlatenParked 为假或 PlatenInPosition 为真：故障码 22。
26. 阶段属于 50、60 且 JoinContact 为假，或 ForceN 不在 350.0 至 450.0 N 之间：故障码 23。
27. 阶段属于 65、80、90、91 且 UpperReleased 为假或 UpperHeld 为真：故障码 24。

诊断取调用开始阶段，不以正常推进后的阶段补报同扫描新诊断。已锁存首故障不被后续输入覆盖；新故障不能被同扫描 ResetCmd 清除。未标阶段限制的诊断也适用于等待或完成阶段。

## R07 故障保持与人工恢复

只在调用开始已经处于锁存故障时接受人工复位。ResetCmd 必须成立，并且以下条件必须全部按所列逻辑满足：（（SafetyOK成立，并且AirOK成立，并且DriveReady成立，并且DriveAlarm不成立，并且TemperatureValid成立，并且PlatenTempC不小于0.0，并且PlatenTempC不大于280.0，并且LowerOpen成立，并且LowerClamped不成立，并且UpperReleased成立，并且UpperHeld不成立，并且WorkpiecePresent不成立，并且UpperPartPresent不成立，并且PartsOpen成立，并且HeatContact不成立，并且JoinContact不成立，并且PlatenParked成立，并且PlatenInPosition不成立），并且PlatenTempC为有限 binary32 数，并且ForceN为有限 binary32 数，并且CollapseMm为有限 binary32 数）。满足时清除故障码，返回 装入相容热塑料壳体两半，热板在隔离停放位预热（HMI 0）。不额外增加其他输入条件；条件不满足则保持原故障。

有效复位将本周期的事件历史恢复为尚未发生，本批计量值和进度记录恢复为零；累计 GoodCount、RejectCount 保留。本次恢复调用不再处理正常工序或新启动，启动沿仍被观察并消耗。后续非故障调用重新按全局诊断规则检查，非法周期或测量输入不因前次成功恢复而永久豁免。

## R08 动作与状态输出

StateCode 每扫描取当前工艺阶段码。Busy 只在阶段不属于 0、90、91、999 时为真。CycleDone 只在阶段 90 或 91 时为真。Fault 只在阶段 999 时为真。FaultCode 在无故障时为零。

LowerClampCmd 在阶段 10、20、30、35、40、50、60、65 时为真，其他情况撤销。

LowerReleaseCmd 仅在阶段 80 且 PartsOpen、HeatContact 不成立、JoinContact 不成立、PlatenParked 成立、PlatenInPosition 不成立、UpperReleased 成立、UpperHeld 不成立时请求，其他情况撤销。

UpperGripCmd 在阶段 10、20、30、35、40、50 时为真，其他情况撤销。

UpperReleaseCmd 仅在阶段 60 且冷却加压时间满足记录成立、PlatenParked 成立、PlatenInPosition 不成立时请求，其他情况撤销。

PlatenInCmd 仅在阶段 20 且 PartsOpen、LowerClamped、UpperHeld、WorkpiecePresent、UpperPartPresent 均成立时请求，其他情况撤销。

PlatenOutCmd 仅在阶段 40 且焊面分离完成记录成立、热板撤出并回到停放位记录不成立、PartsOpen、LowerClamped、UpperHeld、WorkpiecePresent、UpperPartPresent 均成立时请求，其他情况撤销。

HeatApproachCmd 仅在阶段 30 且 PlatenInPosition、LowerClamped、UpperHeld、WorkpiecePresent、UpperPartPresent、TemperatureValid 均成立，且 PlatenTempC 在 230.0 至 250.0 °C 之间时请求，其他情况撤销。

HeatHoldCmd 仅在阶段 35 时为真，其他情况撤销。

PartsOpenCmd 在以下任一情况请求：阶段 40 且焊面分离完成记录不成立、PlatenInPosition、LowerClamped、UpperHeld、WorkpiecePresent、UpperPartPresent 均成立；或阶段 65 且 UpperReleased 成立、UpperHeld 不成立、PlatenParked 成立、PlatenInPosition 不成立。其他情况撤销。

JoinCmd 仅在阶段 40 且焊面分离完成记录和热板撤出并回到停放位记录均成立、PlatenParked 成立、PlatenInPosition 不成立、LowerClamped、UpperHeld、WorkpiecePresent、UpperPartPresent 均成立时请求，其他情况撤销。

ForceHoldCmd 在阶段 50、60 时为真，其他情况撤销。

HeaterEnable 在阶段不等于 999 时为真，其他情况撤销。

MotionAbort 仅在阶段 999 时为真，其他情况撤销。

Quarantine 在塌陷量超出合格窗口记录成立，或阶段 999 且热板接触贴合建立记录成立时为真，其他情况撤销。

QualityOK 仅在阶段 90 时为真，其他情况撤销。

QualityNOK 仅在阶段 91 时为真，其他情况撤销。

未要求的 BOOL 动作每次都写 FALSE，不能保留旧命令。StateCode、计数及全部输出每次完整更新。

## R09 数值与时间语义

REAL 使用 IEEE 754 binary32，按最近值、偶数舍入；包含 NaN、正负无穷、正负零及次正规数，不用 LREAL 或快速浮点替代。DINT 按有符号 32 位模运算。CycleMs 单位毫秒；其正常合法范围及非法时的诊断按 R06，故障恢复仅按 R07。

持续工艺中，只有明确列出的等待上限才导致超时；没有终止反馈时不得给持续运行阶段添加额外总时限。外部反馈不假设必然最终到达。夹紧与松夹不得同时请求；PlatenInCmd 必须有夹具和工件在位；PlatenOutCmd 必须有分离完成且热板在位；JoinCmd 必须有热板停放且工件在位。

## R98 扫描与边界的共同约定

新实例从等待阶段开始，故障码、累计计数和本批数值记录为零，本周期事件历史均为尚未发生。每个调用只使用一次采样输入。开始时已故障则只处理所列恢复条件；否则先按故障列表的先后顺序锁存第一个全局诊断，命中时不再正常推进。未发生全局故障才处理正常工艺，正常完成反馈或已规定的质量判定优先于同阶段等待超时；一调用最多接受一个工艺阶段规则。

各项时限在累计等待达到或超过门槛时成立，恰好相等也属于到期；不能把“超过”理解为必须再多等一个扫描。进入阶段的扫描不计入新阶段等待，从下一调用开始累加 CycleMs；没有阶段变化的事件确认不清等待时间。各阶段不得串用计时。所有输出在调用末尾按已接受事件和同一采样输入完整更新。

每个扫描都观察启动沿，包括故障和恢复扫描。未被接受的启动不排队，保持按下不能在恢复后自行开始。新故障不能在同一扫描被复位；完成交接和新启动也不能合并为同一调用。累计合格/拒收计数仅在相应完成阶段被新进入时加一，交接及人工复位不清零。REAL 阈值按 binary32 最近偶数舍入解释，DINT 运算遵循有符号32位模语义。
