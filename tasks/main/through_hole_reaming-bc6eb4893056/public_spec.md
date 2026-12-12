## R01 交付与接口

编写 IEC 61131-3 ST 功能块 DUT。仅提交完整 ST，注释使用 (* ... *)，不包含 PROGRAM、CONFIGURATION、内联 C 或厂商专有语法。内部变量、辅助块、阶段表示和存储布局自由，标识符不得与 IEC 类型、内置函数产生大小写不敏感重名。

BOOL 输入：SafetyOK、AutoMode、StartCmd、StopCmd、ResetCmd、CycleAck、WorkpiecePresent、AirOK、ClampClosed、ClampOpen、HeadTop、AxisStopped、SpindleStopped、DriveEnabled、DriveAlarm、ToolIdentityValid、PrepMeasurementValid、CoolantEnabled、CoolantFlow、CoolantReturnClear。DINT 输入 CycleMs，单位 ms。REAL 输入 PreBoreDiameterMm、DepthMm、SpindleRpm、CoolantPressureMPa、TorqueNm。

DINT 输出：StateCode、FaultCode、GoodCount、RejectCount。BOOL 输出：Busy、CycleDone、Fault、ClampCloseCmd、ClampOpenCmd、CoolantCmd、SpindleRun、FeedIn、FeedOut、MotionAbort、QualityOK、QualityNOK。REAL 输出：DepthSetpointMm、SpeedSetpointRpm。

SafetyOK 是外部独立保护系统许可；监督动作请求不等于执行器真实动作反馈。机械保持、独立联锁、驱动内部闭环及化学/热力过程的实体安全由外部系统承担。本任务只评价规定的接口轨迹，不表示现场安全认证。

## R02 工艺与设备分工

已预制通孔装件 → 夹紧并核对预孔直径余量 → 建立内冷 → 主轴加速 → 连续进给铰削并采到实际切削负载 → 保持旋转与内冷进给退刀 → 孔外停主轴 → 停内冷泄压与回液确认 → 松夹；预孔余量不合格不启动切削，失速/失冷却/过载时停进给并进入受监督恢复。

## R03 初值与扫描语义

新实例从等待阶段（0）开始，故障码和计数为零。公开 HMI 码固定为：等待 0、夹紧 10、预孔核对 15、内冷建立 20、主轴加速 25、进给铰削 30、退刀 35、停主轴 40、停内冷 50、松夹分流 80、完成 90、拒收 91、锁存故障 999。91 为拒收码，本任务可进入，RejectCount 在首次进入 91 时增加一次。

每次调用最多推进一个正常工序，所有动作和状态输出反映本次调用结束时的阶段。新进入工序的调用不计入该工序后续等待时间；从下一次调用累计 CycleMs。等待、完成和故障没有工序超时。内部变量名称、计时和边沿存储方式不属于公开接口。

## R04 新周期启动与预孔核对

只在等待阶段（0）接受新的 StartCmd 上升沿，同时要求 AutoMode、WorkpiecePresent、ClampOpen、ToolIdentityValid、PrepMeasurementValid、HeadTop、AxisStopped、SpindleStopped 成立，SpindleRpm 小于或等于 1.0，CoolantFlow 不成立，CoolantPressureMPa 小于或等于 0.05，CoolantReturnClear 成立。全局故障仍优先。未满足条件的启动不排队，持续按住不重复触发；在故障或恢复中按住的启动也必须释放后再按才能开始。

接受周期后进入夹紧阶段（10）。收到 ClampClosed 才进入预孔核对阶段（15）。

在预孔核对阶段，若 PreBoreDiameterMm 在 9.7 至 9.85 之间（含边界），记录“预孔合格”并进入内冷建立阶段（20）。若 PreBoreDiameterMm 不在该范围内，记录“预孔不合格”并直接进入松夹分流阶段（80），不启动切削。预孔核对阶段允许等待 4000 ms，超时锁存故障码 115。

## R05 内冷建立与主轴加速

内冷建立阶段（20）要求 CoolantFlow 成立，且 CoolantPressureMPa 在 0.5 至 1.5 之间（含边界），满足后进入主轴加速阶段（25）。该阶段允许等待 4000 ms，超时锁存故障码 120。

主轴加速阶段（25）要求 SpindleRpm 在 900.0 至 1100.0 之间（含边界）且 SpindleStopped 不成立，满足后进入进给铰削阶段（30）。该阶段允许等待 4000 ms，超时锁存故障码 125。

## R06 进给铰削与退刀

进给铰削阶段（30）执行连续进给。若 DepthMm 大于或等于 15.0 且已记录“切削负载确认”，则记录“深度到达”并进入退刀阶段（35）。若尚未记录“切削负载确认”，但 DepthMm 大于或等于 1.0 且 TorqueNm 大于或等于 0.2，则记录“切削负载确认”并保持在进给铰削阶段。该阶段允许等待 4000 ms，超时锁存故障码 130。

退刀阶段（35）保持正向旋转与内冷，按进给方式退出孔。若 HeadTop 和 AxisStopped 同时成立，记录“刀具退出”并进入停主轴阶段（40）。该阶段允许等待 4000 ms，超时锁存故障码 135。

## R07 停主轴与停内冷

停主轴阶段（40）要求 SpindleStopped 成立且 SpindleRpm 小于或等于 1.0，满足后进入停内冷阶段（50）。该阶段允许等待 4000 ms，超时锁存故障码 140。

停内冷阶段（50）要求 CoolantFlow 不成立，CoolantPressureMPa 小于或等于 0.05，且 CoolantReturnClear 成立，满足后进入松夹分流阶段（80）。该阶段允许等待 4000 ms，超时锁存故障码 150。

## R08 松夹分流与完成

松夹分流阶段（80）根据历史记录决定去向。若 ClampOpen 成立且“预孔不合格”记录为真，进入拒收阶段（91）。若 ClampOpen 成立且“预孔合格”、“切削负载确认”、“深度到达”、“刀具退出”记录均为真，且“预孔不合格”记录为假，进入完成阶段（90）。该阶段允许等待 4000 ms，超时锁存故障码 180。

完成阶段（90）和拒收阶段（91）均需 CycleAck 且 WorkpiecePresent 为假才回等待阶段（0）。GoodCount 只在首次进入完成阶段（90）时增加一次；RejectCount 只在首次进入拒收阶段（91）时增加一次。持续完成不得重复增加。计数不因确认或故障复位清零。

## R09 工艺指令与输出

DepthSetpointMm 始终为 15.0 mm，包括等待、完成和故障。SpeedSetpointRpm 始终为 1000.0 rpm。

ClampCloseCmd 在夹紧、预孔核对、内冷建立、主轴加速、进给铰削、退刀、停主轴、停内冷阶段为真；其他阶段为假。

ClampOpenCmd 仅在松夹分流阶段（80）且 HeadTop、AxisStopped、SpindleStopped 成立，SpindleRpm 小于或等于 1.0，CoolantFlow 不成立，CoolantPressureMPa 小于或等于 0.05，CoolantReturnClear 成立时发出；其他情况撤销。

CoolantCmd 在内冷建立、主轴加速、进给铰削、退刀、停主轴阶段为真；其他阶段为假。

SpindleRun 在主轴加速、进给铰削、退刀阶段为真；其他阶段为假。

FeedIn 仅在进给铰削阶段（30）且 ClampClosed、WorkpiecePresent、ToolIdentityValid 成立，SpindleRpm 在 900.0 至 1100.0 之间，SpindleStopped 不成立，CoolantFlow 成立，CoolantPressureMPa 在 0.5 至 1.5 之间时请求；其他情况撤销。

FeedOut 仅在退刀阶段（35）且 ClampClosed、WorkpiecePresent、ToolIdentityValid 成立，SpindleRpm 在 900.0 至 1100.0 之间，SpindleStopped 不成立，CoolantFlow 成立，CoolantPressureMPa 在 0.5 至 1.5 之间时请求；其他情况撤销。

MotionAbort 仅在锁存故障（999）时为真；其他情况为假。

QualityOK 仅在完成阶段（90）为真；QualityNOK 仅在拒收阶段（91）为真。

未要求的 BOOL 动作每次都写 FALSE，不能保留旧命令。

## R10 全局诊断顺序

若调用开始时还未处于锁存故障，按调用开始时的阶段和当前采样输入依次检查，第一项成立即锁存，当前扫描不再正常推进：

1. SafetyOK 为假：1。
2. 周期工序执行中（阶段不属于 0、90、91）StopCmd 为真：2。
3. 周期工序执行中（阶段不属于 0、90、91）AutoMode 为假：3。
4. CycleMs 小于或等于 0 或大于 100：4。
5. PreBoreDiameterMm 为 NaN 或正负无穷：900。
6. DepthMm 为 NaN 或正负无穷：901。
7. SpindleRpm 为 NaN 或正负无穷：902。
8. CoolantPressureMPa 为 NaN 或正负无穷：903。
9. TorqueNm 为 NaN 或正负无穷：904。
10. AirOK 为假：5。
11. ClampClosed 与 ClampOpen 同时为真：6。
12. DriveEnabled 为假、DriveAlarm 为真或 CoolantEnabled 为假：7。
13. 阶段属于 10、15、20、25、30、35、40、50 且 WorkpiecePresent 为假：8。
14. 阶段属于 15、20、25、30、35、40、50 且 ClampClosed 为假：9。
15. 阶段属于 10、15、20、25、30、35 且 ToolIdentityValid 为假：10。
16. 阶段属于 10、15 且 PrepMeasurementValid 为假：11。
17. 阶段属于 25、30、35、40 且（CoolantFlow 为假或 CoolantPressureMPa 不在 0.5 至 1.5 之间）：12。
18. 阶段属于 30、35 且（SpindleRpm 不在 900.0 至 1100.0 之间或 SpindleStopped 为真）：13。
19. 阶段属于 0、10、15、20、25、40、50、80、90、91 且 HeadTop 为假：14。
20. HeadTop 为真且 DepthMm 大于 0.1：15。
21. SpindleStopped 为真且 SpindleRpm 大于 1.0：16。
22. DepthMm 小于 0.0 或大于 15.5：17。
23. CoolantPressureMPa 小于 0.0 或大于 1.6：18。
24. TorqueNm 小于 0.0 或大于 3.0：19。
25. 阶段为 30 且 DepthMm 大于或等于 3.0 且 TorqueNm 小于 0.1：20。
26. 阶段属于 0、10、15、20、50、80、90、91 且 SpindleStopped 为假：21。
27. 阶段属于 0、10、15、80、90、91 且（CoolantFlow 为真或 CoolantPressureMPa 大于 0.05 或 CoolantReturnClear 为假）：22。
28. PreBoreDiameterMm 小于 0.0 或 SpindleRpm 小于 0.0：23。

## R11 故障保持

保持首个 FaultCode，后续诊断不覆盖。故障中 MotionAbort 为真，夹紧、松夹、冷却、主轴、进给输出为假，速度及深度指令保持设定值但无动作请求；不由 PLC 发起自动退丝、松夹或重新加工。发生新故障的同一次调用，即使 ResetCmd 同时为真也不能立刻清除该故障。

## R12 外部恢复

只在调用开始已经处于锁存故障时接受人工复位。ResetCmd 必须成立，并且以下条件必须全部按所列逻辑满足：（（SafetyOK成立，并且AirOK成立，并且ClampOpen成立，并且ClampClosed不成立，并且DriveEnabled成立，并且DriveAlarm不成立，并且CoolantEnabled成立，并且ToolIdentityValid成立，并且PrepMeasurementValid成立，并且HeadTop成立，并且AxisStopped成立，并且SpindleStopped成立，并且SpindleRpm不大于1.0，并且CoolantFlow不成立，并且CoolantPressureMPa不大于0.05，并且CoolantReturnClear成立），并且PreBoreDiameterMm为有限 binary32 数，并且DepthMm为有限 binary32 数，并且SpindleRpm为有限 binary32 数，并且CoolantPressureMPa为有限 binary32 数，并且TorqueNm为有限 binary32 数）。满足时清除故障码，返回 已预制通孔装夹前确认刀具、测量和运动原位（HMI 0）。不额外增加其他输入条件；条件不满足则保持原故障。

有效复位将本周期的事件历史恢复为尚未发生，本批计量值和进度记录恢复为零；累计 GoodCount、RejectCount 保留。本次恢复调用不再处理正常工序或新启动，启动沿仍被观察并消耗。后续非故障调用重新按全局诊断规则检查，非法周期或测量输入不因前次成功恢复而永久豁免。

## R13 状态、数值和互锁约定

Busy 只表示上述周期工序（阶段不属于 0、90、91、999）；CycleDone 只在完成或拒收阶段；Fault 只在锁存故障；FaultCode 在无故障时为零。StateCode、计数及全部输出每次完整更新。

REAL 使用 IEEE 754 binary32，按最近值、偶数舍入；包含 NaN、正负无穷、正负零及次正规数，不用 LREAL 或快速浮点替代。DINT 按有符号 32 位模运算。夹紧与松夹不得同时请求；FeedIn 必须有夹紧、工件在位、刀具有效、主轴转速正常、冷却正常；FeedOut 必须有夹紧、工件在位、刀具有效、主轴转速正常、冷却正常。

## R98 扫描与边界的共同约定

新实例从等待阶段开始，故障码、累计计数和本批数值记录为零，本周期事件历史均为尚未发生。每个调用只使用一次采样输入。开始时已故障则只处理所列恢复条件；否则先按故障列表的先后顺序锁存第一个全局诊断，命中时不再正常推进。未发生全局故障才处理正常工艺，正常完成反馈或已规定的质量判定优先于同阶段等待超时；一调用最多接受一个工艺阶段规则。

各项时限在累计等待达到或超过门槛时成立，恰好相等也属于到期；不能把“超过”理解为必须再多等一个扫描。进入阶段的扫描不计入新阶段等待，从下一调用开始累加 CycleMs；没有阶段变化的事件确认不清等待时间。各阶段不得串用计时。所有输出在调用末尾按已接受事件和同一采样输入完整更新。

每个扫描都观察启动沿，包括故障和恢复扫描。未被接受的启动不排队，保持按下不能在恢复后自行开始。新故障不能在同一扫描被复位；完成交接和新启动也不能合并为同一调用。累计合格/拒收计数仅在相应完成阶段被新进入时加一，交接及人工复位不清零。REAL 阈值按 binary32 最近偶数舍入解释，DINT 运算遵循有符号32位模语义。
