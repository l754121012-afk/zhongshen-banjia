# 制作技能与专业分工

本页的 15 项可在项目快照内直接阅读。原有 12 项见[技能索引](skill-index.md)。其中两项重合，共 25 项不同的技能。按本轮玩家问题选择最少的入口。

|制作任务|先读什么，怎样用|
|---|---|
|首个展示 Demo 与核心玩法融合|[可玩基础与原创切片](production/skills/rebuild-gameplay-slice/SKILL.md)。用一款成熟游戏的正常局面校准整体品质，在本作试两种做法，核对哪条线索让玩家改变决定。|
|新手教学与迁移|[关卡教学](production/skills/onboarding-and-teaching/SKILL.md)。玩家能跟着提示行动后，换一个条件、撤掉答案，观察他能否自行应用。在预期需要文字的游戏中保留必要短释。|
|信息层级、界面和导航|[UI 信息与反馈](production/skills/ui-ux-and-feedback/SKILL.md)决定行动前必须看见什么，[游戏 UI/UX](production/skills/game-ui-ux/SKILL.md)处理焦点、返回和缩放，[Godot 控件](production/skills/godot-ui-control/SKILL.md)用于引擎实现。用常见设备在拥挤态实际做出一次选择，再取消。|
|人物动作与操控|[动作表现与手感](production/skills/game-feel-and-juice/SKILL.md)检查预备、接触和随动，[动画系统](production/skills/animation-systems/SKILL.md)检查重心、混合与中断，[Godot 动画](production/skills/godot-animation/SKILL.md)制作动画片段和状态过渡。实际时机取决于本作输入、镜头和碰撞。|
|敌人出招与打击感|[战斗设计](production/skills/combat-design/SKILL.md)检查回避机会和多人遭遇，[打击反馈](production/skills/game-feel/SKILL.md)调整普通、强化、打空与格挡的可见差异。|
|预警、命中与消散|[玩法特效](production/skills/craft-gameplay-vfx/SKILL.md)附[二维轻重命中样例](production/skills/craft-gameplay-vfx/assets/impact_2d.gd)。[着色器与特效](production/skills/shaders-and-vfx/SKILL.md)用于制作与预算，[Godot 着色器](production/skills/godot-shaders/SKILL.md)用于材质接入。在战斗镜头和实战密度下比对实际判定与视觉范围。|
|视觉整合与里程碑交付|[主美与可读性](production/skills/art-direction-and-readability/SKILL.md)将最终镜头与已确认样板对照。[实机岗位复核](production/skills/review-playable-presentation/SKILL.md)给出每个岗位的可退回情形。交付结论按[制作人放行](delivery-review.md)执行。|

## 专业方法与依据

- 策划用[游戏设计拆解](https://github.com/chenergou847/game-design-teardown/blob/4f01c402a0a3ea069fb0c61774abbe92e93cbc07/SKILL.md)把资料里的规则和自己的归因分开。取原作实际局面，列行动前信息、替代方案、成本和后续状态。缺乏精确时序就记录待测。
- 跨作品组合用[设计承诺冲突分析](https://github.com/tielur/claude-game-studiokit/blob/68bc1038c06f2c6569f7133e0bce7aa4b8395417/plugins/game-design/skills/cursed-problems/SKILL.md)。在基准版和融合版尝试争取最大收益，看哪项原作体验被最优打法挤掉。先用实机反例判断冲突能否通过条件或局面解决。[原作者 GDC 演讲](https://gdcvault.com/play/1026336/Cursed-Problems-in-Game)
- 首次理解单独取证。无提示记录玩家首步、误判、卡点及变式中的选择，再问当时以为会发生什么。比较首次上手的两个版本时分开用初见者。深度与乐趣观察熟练后主动尝试的变化、自然停止时的决定和理由；少量玩家仅支持有条件的观察。[试玩设计](https://github.com/tielur/claude-game-studiokit/blob/68bc1038c06f2c6569f7133e0bce7aa4b8395417/plugins/game-design/skills/playtest-plan/references/framework.md)
- 交付前查实际断言和当前构建。参考[阶段评审](https://github.com/Donchitos/Claude-Code-Game-Studios/blob/abc0de79d6ceb0b5d7aa693945849b3937afbe6a/.claude/skills/gate-check/SKILL.md)和[证据审查](https://github.com/Donchitos/Claude-Code-Game-Studios/blob/abc0de79d6ceb0b5d7aa693945849b3937afbe6a/.claude/skills/test-evidence-review/SKILL.md)的退回与待评区别。短交互可借[定点交互验证](https://github.com/NetX-lab/GameGen-Verifier/blob/2604b6b7330ca93c2e9fcb1036daf8cdf660aade/skills/short-interaction-verification/SKILL.md)，先确认正常入口也能走到该局面。原版工具面向浏览器。
- 主美复核同尺度实机样板，意见定位到对象、画面位置或帧。[主美职责示例](https://github.com/indie-game-studio-ai/indie-game-studio/blob/56cfeba46739563540f0d9f393e38a46b434e1b2/roles/art-director.md) · [Riot 实战可读性](https://www.leagueoflegends.com/en-us/news/dev/clarity-in-league/)

上述专业方法已写入本地流程，外链供查原文。本包三项中文技能由本工作流编写。七项来自 [Gamestack 固定版本](https://github.com/rondorkerin/gamestack/tree/0419358df31455e63820bdd89f3c5b446665f604/plugins/gamestack/skills)，其中动画系统仅缩短发现描述以适应本机格式。五项来自 [Gamedev Skills 固定版本](https://github.com/gamedev-skills/awesome-gamedev-agent-skills/tree/c6ca6c41c839b68319ffc08430b99ab768debc32/skills)。[MIT 许可](production/licenses/gamestack/LICENSE) · [Apache 许可](production/licenses/gamedev-skills/LICENSE) · [原作者通知](production/licenses/gamedev-skills/NOTICE)
