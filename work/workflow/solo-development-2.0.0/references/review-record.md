# 可选的本地放行记录

沿用项目现有记录即可。需要在交付入口自动拦截资料错版和漏项时，用 Python 3.9+ 运行[检查程序](production/check_review.py)，只用标准库。临时试用可用下例。局部修字不要求建表。

## 锁定交付用途

开工时由制作人在 contract.json 锁定本轮用途、运行所需输入和检查负责人。文件路径相对于合同所在目录，须可访问、内容非空。列打包程序、资源和配置，或直接运行工程所依赖的入口、场景、脚本及资产。没有列入的运行依赖无法由脚本检测。记录中可反复指向同一构建、同一份原速片段和同一交接。

首个 Demo 合同示例中的入口、包、片段和定位须换成本项目真实内容。

```json
{
  "workflow_version": "2.0.0",
  "delivery": ["first-demo"],
  "entry": "game.exe",
  "build_files": ["game.exe", "game.pck"],
  "reference": {"source": "reference.mp4", "moment": "00:12 判断前，00:19 选择兑现"},
  "checks": {
    "route": "制作人兼 QA",
    "choice": "主策",
    "alternative": "主策",
    "art": "主美",
    "design": "主策"
  }
}
```

entry 可填启动程序、工程入口、既有启动器或浏览器试玩链接。用网址交付时，build_files 仍登记本次部署包或可核对部署版本的清单，制作人从网址实际进入，核对线上版本与这批资料相符。脚本仅记录网址，不联网核验。

reference.source 用能回看的相对文件路径或网页链接，moment 写到时间、场次或可重走的具体局面。没有在线片段时，可引用已有交接或存档，并在 moment 指明作品版本、交接小节、正常进入路线及判断和兑现位置。制作人亲自确认参考能重看。现有样板可作为本作基线，合同中的主参考指向约定借用品质的那款作品。

| 2.0 用途 | 必需检查及观察内容 |
| --- | --- |
| first-demo | route 记录真实入口的自然走法、恢复及易漏走法。choice 与 alternative 各填 action，写明输入或选择。observation 分别写所见线索、谁受影响、后果和能继续或重试的路线。art、design 分别指同版“判断前／兑现时”与主参考的对应位置，写约定目标、当版最大差距和结论。 |
| major-feedback | 同样填写 entry、reference。另在合同填 target（玩家可验证的前后改善）、preserve（已认可的优点，暂无时如实写明）和 previous_build_files（仍可启动的上版所需文件列表）。checks 填 route（可对照的实机局面）、change（原速下能察觉的变化）、improvement（按原目标改善的行为与结果）、retained（保住或退化的原有优点）。 |
| milestone、patch | 二选一，合同中只需版本、用途、构建输入和本轮自定的负责人／检查项。小修一般直接用既有测试。 |

如两种严格用途都适用，delivery 填 ["first-demo", "major-feedback"]，合并上述项并共用 route。对实际受影响的 UI、动作、声音等职责可在 checks 增加项目自己的检查项。一个人可兼任多项。

## 采证及评审

在实际采集时给文件标记构建身份。从合约所在目录外也能运行，资料文件名始终按合同所在目录解释。例如以下一条命令可供多项引用。旧图在新版本上重新出摘要仍是旧图，受影响项应在实际新构建上复跑。

```text
python check_review.py stamp contract.json play.mp4
```

制作人在现有 review.json 的 checks 下用同名项登记。outcome 取 pass、block 或 unassessed。observation 是审阅人真正看到的现象及位置。通过项的 proof 直接填采集命令返回的对象。两种严格用途还要在报告一级记录 first_play，无真人时可以给定向试玩，资料检查成功仅表示内部登记齐备。以下是首 Demo 报告的待证起点。

```json
{
  "checks": {
    "route": {"outcome": "unassessed", "observation": ""},
    "choice": {"outcome": "unassessed", "action": "", "observation": ""},
    "alternative": {"outcome": "unassessed", "action": "", "observation": ""},
    "art": {"outcome": "unassessed", "observation": ""},
    "design": {"outcome": "unassessed", "observation": ""}
  },
  "first_play": {"status": "pending", "observation": "初见者会如何解释刚才发生的变化？"}
}
```

已有真人初见观察时，将 first_play.status 填 observed，observation 填无提示时实际做了什么、本人怎样解释，proof 引用当版观察记录。初见问题仍待验证时用 pending 写待试问题。单独处理重大反馈且目标只涉及审美或熟手手感等时，允许填 not_applicable，在 observation 写初见不适用的理由，熟手观察随 improvement 登记。首 Demo 和双用途都需要 observed 或 pending。内部自玩、代理通关和有提示的观察各按原范围保留。

重大反馈发现退化时将 retained 记 block，写清继续交付上版及返修点。缺目标改善证据时 improvement 保持 unassessed。已证无改善则记 block。

## 让真实交付入口指定要求

2.0 的调用方从当前交付目的传入用途，不能从待验合同中照抄，也不能仅靠修改任务名称将严格用途改为局部补丁。首 Demo、重大反馈和两者叠加的三种调用如下。

```text
python check_review.py verify contract.json review.json --for first-demo
python check_review.py verify contract.json review.json --for major-feedback
python check_review.py verify contract.json review.json --for first-demo major-feedback
```

一般里程碑和补丁传 --for milestone 或 --for patch。已固定 1.0 的项目可继续用原合同及原命令，无版本字段的有效旧记录沿用 1.0 语义，仅给旧版结论。指定 2.0 用途会拒绝旧记录。2.0 合同遗漏用途参数、合同和入口用途不符、版本未知，均需复验。

退出码 0 表示本次指定用途的登记和摘要匹配，1 表示有记录的阻断，2 表示输入无效、错版或缺证。未通过时停止该交付步骤。程序只核验文件、摘要、用途及记录结构。主参考是否可比、是否来自正常实机、选择是否真的不同、原速能否察觉、当版有无改善和真人判断范围，都由制作人查看材料并签定结论。
