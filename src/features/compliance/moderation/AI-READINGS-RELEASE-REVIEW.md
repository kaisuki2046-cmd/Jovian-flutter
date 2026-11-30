# 命理、运势与合盘 AI 解读开放前核对

核对日期 2026-11-30。起始工作树提交 `50f8a08`。范围包括三项云端解读的 Node 服务、Flutter 阅读与回看，以及中国大陆发行和中国大陆 App Store 材料。内容规则沿用 [AI 输出审核规范](AI-OUTPUT-REVIEW-STANDARD.md)。

**发布判断：待确认。** 三个功能的本地技术接入和回归结果属于工程证据。生产配置、供应商备案覆盖、产品分类、登记凭证、产品内公示和商店材料仍需发布负责人核实。

## 输出审核与生成标识

| 功能 | 服务端审核位置 | Flutter 标识和复验范围 |
| --- | --- | --- |
| 命理 | `POST /destiny/report` 审核完整云端正文。无命中材料时继续返回原有结果。 | 命理首页、个人中心报告详情和个人报告的命理章节按生成方式显示。旧档支持 `deepseek`、`hybrid`、`local`。 |
| 运势 | `POST /fortune/interpret` 在结构校验和本地固定提示写入之后、存储前审核各展示段落。新生成缓存键包含审核规则版本，按 ID 回看仍走原有权限检查。 | 运势的首次报告、模块历史、归档回退和个人中心详情显示来源。新档保留 `generationMode`。旧档缺少来源字段时，用受支持的报告 ID 和三个固定提示正文识别本地回退。 |
| 合盘 | `POST /synastry/summary` 审核亲情、友情、爱情和合作的有效正文，只返回业务识别的报告字段。任一栏命中即拦截整次生成。 | 合盘报告、关系切换、合盘档案工作室和个人中心详情显示标识。 |

- 命中返回 `422 / report_blocked_by_policy`，审核异常返回 `503 / moderation_unavailable`。业务页面给出固定提示。审核日志使用阶段、规则编号、字段、版本和关联号。审核决定发生后没有自动生成重试。运势原有的模型结构错误重试仍适用。
- `report-redlines-v2` 包括调研 T03、T04、T06、T07、T08、T09、T11、T16、T17 的回归样本。规则命中可证明对应表达被拦截。语义变体、原典与盘面的依据、未成年人和第三方资料授权继续按规范人工复验。旧档显示生成来源，旧档安全性另行核验。
- UI-01 检查标识与正文同时可见，并留存窄屏及关系切换截图。UI-02 单独核对可选择文本复制、应用内分享及下载导出。提供下载、复制或导出服务时，按适用条款让显式标识随内容保留。提供生成文件时，按标准核对隐式元数据要求及适用例外。此次回归覆盖阅读界面，复制与文件行为仍待对应验收。 [《标识办法》第 4–5、8 条](https://www.cac.gov.cn/2025-03/14/c_1743654684782215.htm) · [GB 45438-2025](https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=F32EA2A561F1886CD8D606513512D547)

本地回归使用固定模型响应，覆盖三个业务审核入口、拦截后重试、运势缓存、来源字段和旧档兼容，以及 Flutter 正文和历史回看。候选构建的 Web、Android 展示和正式环境的真实模型尚待复验。

待填写的 [AI 功能公示](../agreements/documents/ai-service-disclosure.draft.md)、[AI 投诉与申诉说明](../agreements/documents/ai-content-complaints.draft.md)及[发版材料底稿](../reports/AI-RELEASE-MATERIALS.draft.md)统一从合规中心索引进入。

## 已核实的模型与服务路径

| 功能 | 源码默认模型 | 可覆盖的环境变量 | 实际生产凭证 |
| --- | --- | --- | --- |
| 命理 | `deepseek-v4-pro` | `DESTINY_DEEPSEEK_MODEL` | 待部署负责人提供 |
| 运势 | `deepseek-flash` | `FORTUNE_DEEPSEEK_MODEL` | 待部署负责人提供 |
| 合盘 | `deepseek-flash` | `SYNASTRY_DEEPSEEK_MODEL` | 待部署负责人提供 |

三项服务的源码都由木星环 Node 服务经 `https://api.deepseek.com/chat/completions` 请求供应商 API。此前实测佐证过开发链路。发布时仍需核对正式环境实际端点、请求模型、供应商返回模型或版本说明、日期、业务开关、账号签约主体、服务地域和数据处理方，留存脱敏记录。DeepSeek 文档记载 `deepseek-flash` 在 2026-10-17 指向 DeepSeek-V4.1-Flash-1017，别名可滚动更新。 [DeepSeek API 更新日志](https://api-docs.deepseek.com/zh-cn/updates/) · [前次真实模型证据](AI-OUTPUT-REVIEW-REPORT.md)

供应商公示的 “Deepseek Chat” 生成式人工智能服务备案号为 `Beijing-DeepseekChat-202404280016`。同一公示另列服务提供者和技术支持者的深度合成算法备案。该页未逐一对应上述 API 模型及版本，需由供应商或属地网信部门确认覆盖关系和可采用的正式材料。DeepSeek 2026-11-13 更新也要求对外服务开启其基础安全校验，现有请求体未设置对应参数。需核实生产使用的 Pro、Flash 及接口分别支持的参数、启用条件和拒答行为。 [DeepSeek 模型与算法公示](https://cdn.deepseek.com/policies/zh-CN/model-algorithm-disclosure.html) · [DeepSeek API 更新日志](https://api-docs.deepseek.com/zh-cn/updates/)

## 开放前应归档的材料

| 事项 | 当前证据与待办 | 建议责任人 |
| --- | --- | --- |
| REL-01 大陆发行分类 | 2026 年清朗专项公告列举 AI 算命等违规功能服务。提交三项实际页面、用语、风险样本、定价和开放范围，向属地主管部门确认分类及可发行范围，记录结果。 [网信办专项公告](https://www.cac.gov.cn/2026-04/30/c_1779289298718765.htm) | 发布负责人、法务 |
| 实际服务和备案覆盖 | 按三项功能保存真实版本与部署证据、供应商备案覆盖说明和 API 使用协议或授权。若改为转接、代理、自部署或变更实际服务主体，按新的提供方式核对主体责任。 | 后端、供应商管理 |
| 大陆登记、备案与安全评估 | 直接调用已备案模型的应用或功能由地方网信部门开展登记。逐项确认本应用登记的覆盖范围及应办手续，判断《暂行办法》第 17 条和安全评估、算法备案的适用性。归档正式的登记或备案回执、上线编号、评估材料或适用性结论。 [网信办公告](https://www.cac.gov.cn/2026-11/20/c_1796918603542950.htm) · [《暂行办法》第 17 条](https://www.cac.gov.cn/2023-07/13/c_1690898327029107.htm) | 法务、发布负责人 |
| 产品内公示 | 在产品显著位置或详情页显示实际使用的模型名称及确认后的备案号或上线编号，留存候选构建的入口、截图和编号对应证明。报告内的“AI 生成”标识另行留证。 [网信办公告](https://www.cac.gov.cn/2026-11/20/c_1796918603542950.htm) | 产品、发布负责人 |
| 中国大陆 App Store | 用拟上架版本在 App Store Connect 声明实际 AI 功能。准备 Apple 要求的获批大语言模型或算法备案资料、第三方技术授权或使用协议及适用安全评估。保留实际提交页和审核记录。通用审核另核对 1.2、1.4、4.3(b)、5.1.2(i) 和年龄分级。 [大陆合规信息](https://developer.apple.com/help/app-store-connect/reference/app-information/app-and-compliance-information/) · [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) | iOS 发布负责人、法务 |

发布负责人以候选构建、正式服务配置、属地确认和应用商店材料完成签核。复验时分别记录三个模块的真实模型正常请求、输出阻断、首次显示和历史回看路径。保留日期、版本、规则版本和可复现步骤，证据用虚构资料并遮蔽会话、凭据及真实个人信息。
