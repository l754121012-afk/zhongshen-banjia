# 按当前问题选择游戏开发技能

原创可玩切片、玩法融合及 UI、动画、特效与主美协作从[制作技能与岗位](production-guide.md)进入。下表保留原有 12 项储备与固定版原文。

先看项目契约与已有实现，下面只读命中的一项。局部错字在实际界面验证即可。第三方正文是方法与代码示例；设备、示例数值、审批习惯和脚本依赖需按本作取舍。使用顺序由问题决定。

[离线原文与随附资源](skill-reserve.zip)随同版本的项目快照分发。按表中目录名选读 SKILL.md，脚本只在明确需要时解压到工作目录运行。前 11 项来自 [Apache-2.0 固定版本](https://github.com/gamedev-skills/awesome-gamedev-agent-skills/tree/c6ca6c41c839b68319ffc08430b99ab768debc32)，最后一项来自 [MIT 固定版本](https://github.com/TheMarco/godot-game-skills/tree/06c2366a90ed6f5a286583e069c8358a351696d8)。压缩包保留上游目录名、许可和通知。

|任务|原文／目录名|最小检查|
|---|---|---|
|想法多、验证很慢|[prototype-fast](https://github.com/gamedev-skills/awesome-gamedev-agent-skills/blob/c6ca6c41c839b68319ffc08430b99ab768debc32/skills/workflows/prototype-fast/SKILL.md)|用一个可操作局面检验一个主要疑问，记录保留或裁剪的依据。已批准的方向直接试。|
|漏输入或一次触发两次|[input-systems](https://github.com/gamedev-skills/awesome-gamedev-agent-skills/blob/c6ca6c41c839b68319ffc08430b99ab768debc32/skills/disciplines/input-systems/SKILL.md)|把按下、持续、释放、缓冲消费分开采样；目标设备切换后复验。|
|命中无力或反馈太吵|[game-feel](https://github.com/gamedev-skills/awesome-gamedev-agent-skills/blob/c6ca6c41c839b68319ffc08430b99ab768debc32/skills/disciplines/game-feel/SKILL.md)|普通与重击在同一敌人上对照，反馈从权威事件取数；震动相机后瞄准与判定保持一致。|
|弹窗、手柄或缩放|[game-ui-ux](https://github.com/gamedev-skills/awesome-gamedev-agent-skills/blob/c6ca6c41c839b68319ffc08430b99ab768debc32/skills/disciplines/game-ui-ux/SKILL.md)|开窗、确认、取消、返回各走一次，查初始焦点、可见焦点和背后误触。|
|追随时抖动或看不到威胁|[camera-systems](https://github.com/gamedev-skills/awesome-gamedev-agent-skills/blob/c6ca6c41c839b68319ffc08430b99ab768debc32/skills/disciplines/camera-systems/SKILL.md)|在转向、边缘、遮挡恢复时查可见空间，再比较物理更新与渲染更新的节拍。|
|能力门或路线可达性|[level-design](https://github.com/gamedev-skills/awesome-gamedev-agent-skills/blob/c6ca6c41c839b68319ffc08430b99ab768debc32/skills/disciplines/level-design/SKILL.md)|按真实移动能力量距离，从单向落点尝试返回或继续；保留项目允许的自由解。|
|资产样件与批量替换|[create-game-assets](https://github.com/gamedev-skills/awesome-gamedev-agent-skills/blob/c6ca6c41c839b68319ffc08430b99ab768debc32/skills/disciplines/create-game-assets/SKILL.md)|在最终镜头、同一背景中比轮廓和连续动作；核对尺寸、原点、透明边缘及来源。|
|密集时听不清预警|[audio-design](https://github.com/gamedev-skills/awesome-gamedev-agent-skills/blob/c6ca6c41c839b68319ffc08430b99ab768debc32/skills/disciplines/audio-design/SKILL.md)|隔离提示音和背景音，再回到实战对照。检查总线和设备切换，保留玩家音量设置。|
|道具归属或连锁结算异常|[card-game](https://github.com/gamedev-skills/awesome-gamedev-agent-skills/blob/c6ca6c41c839b68319ffc08430b99ab768debc32/skills/genres/card-game/SKILL.md)|固定实例和触发顺序，剥离其他效果再核对独立贡献；卡面与实战共享结算语义。|
|改存档字段、续玩或中断|[save-systems](https://github.com/gamedev-skills/awesome-gamedev-agent-skills/blob/c6ca6c41c839b68319ffc08430b99ab768debc32/skills/disciplines/save-systems/SKILL.md)|隔离样本中做一次往返、旧版迁移和中断恢复。使用测试存档。|
|进场、特效或高密度卡顿|[performance-optimization](https://github.com/gamedev-skills/awesome-gamedev-agent-skills/blob/c6ca6c41c839b68319ffc08430b99ab768debc32/skills/disciplines/performance-optimization/SKILL.md)|相同种子复现冷启动和拥挤场景，记录帧时间尖峰与约束；修完再验玩法。|
|自动测试绿了但流程仍坏|[godot-game-verification](https://github.com/TheMarco/godot-game-skills/blob/06c2366a90ed6f5a286583e069c8358a351696d8/skills/godot-game-verification/SKILL.md)|核对目标场景、非空断言、完成标记及错误日志；首次使用新检查时加入确定应失败的反例。|

本地验证范围（2026-11-29）：Windows、Godot 4.7.2 标准版、Python 3.14.7。在隔离的双路线样例上，验证脚本接受 9 项通过的断言，拒绝引擎退出码为 0 且有完成标记、但实际报出 4 个断言错误的副本。将断言数量与预期逐项核对仍由用例负责。首次导入若报编辑器配置错误，先核对日志路径、用隔离配置复测，以免误归因给游戏。其余技能本次作为阅读与设计参考。

示例采用的固定窗口、参考分辨率和效果强度只作为起点。运行第三方辅助脚本前检查引擎版本和依赖；先在隔离场景演练。无头检查负责规则、事件和流程；画面、设备听感及初见理解采用各自对应的证据。
