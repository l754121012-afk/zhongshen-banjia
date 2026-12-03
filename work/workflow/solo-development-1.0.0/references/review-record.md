# 可选的本地放行检查

已有项目验收流程可使用同等证据。缺少自动拦截时，可把[检查程序](production/check_review.py)接到里程碑交付步骤。需要 Python 3.9 或更高版本，仅使用标准库。首次试用在临时目录运行。日常错字或局部修正不要求建表。

开工时由制作人锁定本轮检查及负责人，将约定保存成 contract.json。文件名以约定文件所在目录为起点，构建输入应覆盖实际运行的程序、资源包与相关配置；若直接运行工程，列出本轮运行依赖的场景、脚本、资产与配置。遗漏的依赖会降低错版检测能力。可直接使用可重现的打包产物。下面用两个职责表示文件结构。

```json
{"build_files":["game.pck"],"checks":{"target":"玩法与 QA","threat":"特效与主美"}}
```

在实际采集当前证据时运行下式。例如 target 用 trace.txt，threat 用 hit.png。每次返回一段含本轮构建标识及证据摘要的 proof，在对应检查项保留。先前取得的证据沿用其原始记录；在新版本上应重新采集受影响项。重新给旧图生成摘要不会使它成为当版实机图。手工评审可另行核实未变部分的等价性，此轻量工具选择严格复核整组输入。

```text
python check_review.py stamp contract.json trace.txt
python check_review.py stamp contract.json hit.png
```

制作人保存 review.json。每项 outcome 用 pass、block 或 unassessed。observation 写实际所见及生效范围，proof 填入上一步的输出。以下为待证的合法起始状态。

```json
{"checks":{"target":{"outcome":"unassessed","observation":"等待当前构建输入记录"},"threat":{"outcome":"unassessed","observation":"等待战斗镜头复核"}}}
```

```text
python check_review.py verify contract.json review.json
```

退出码 0 表示登记项通过且证据匹配，1 表示已报告阻断，2 表示待复验或输入无效。接入既有交付步骤时，仅 0 可继续该步。脚本检查登记、内容摘要和岗位意见的存在，意见是否如实反映实机、岗位范围是否完整以及目标玩家是否喜欢，仍由制作人核实。
