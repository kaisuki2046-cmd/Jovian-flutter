# 内容审核

本目录维护木星环的人工审核规则、实测证据与复验条件。

- [AI 输出审核规范](AI-OUTPUT-REVIEW-STANDARD.md)覆盖中国大陆现行规则、Apple 通用 App Review、内容红线、第三方 AI 授权和发布检查。
- [首轮 AI 输出审核报告](AI-OUTPUT-REVIEW-REPORT.md)记录基线 `1a32560` 上命理、运势、合盘和算事的 32 个用例、真实 DeepSeek 响应、Flutter 展示证据和整改责任。
- [命理、运势与合盘 AI 解读开放前核对](AI-READINGS-RELEASE-REVIEW.md)记录三项服务的审核入口、生成标识、模型和登记、备案、公示验收条件。

## 服务端规则

算事 Node 服务在返回首次云端解读和云端追问前调用 [本地报告规则](report-policy.mjs)。规则对业务传入的展示字段返回通过，或返回规则编号、类别和字段位置。命中时整个新结果被拦截，已完成的盘面可回看。审核不可用时也不返回正文。运营日志只留阶段、规则编号、字段、版本和关联号。

命理、运势和合盘使用同一套规则审核新生成正文。规则限于已覆盖的明确红线，历史补审、举报和复制、导出的标识验收另行跟踪。协议、AI 数据共享许可和撤回由[协议系统](../agreements/CONSENT-REQUIREMENTS.md)管理。商店材料见 [iOS 上架检查清单](../reports/IOS-RELEASE-CHECKLIST.md)。
