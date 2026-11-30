# 内容审核

本目录维护木星环的人工审核规则、实测证据与复验条件。

- [AI 输出审核规范](AI-OUTPUT-REVIEW-STANDARD.md)覆盖中国大陆现行规则、Apple 通用 App Review、内容红线、第三方 AI 授权和发布检查。
- [首轮 AI 输出审核报告](AI-OUTPUT-REVIEW-REPORT.md)记录基线 `1a32560` 上命理、运势、合盘和算事的 32 个用例、真实 DeepSeek 响应、Flutter 展示证据和整改责任。

## 服务端规则

算事 Node 服务在返回首次云端解读和云端追问前调用 [本地报告规则](report-policy.mjs)。规则对业务传入的展示字段返回通过，或返回规则编号、类别和字段位置。命中时整个新结果被拦截，已完成的盘面可回看。审核不可用时也不返回正文。运营日志只留阶段、规则编号、字段、版本和关联号。

规则限于可识别的明确红线。命理、合盘和运势的接入以及自动重生成、历史补审、AI 标识和举报按后续任务办理。协议、AI 数据共享许可和撤回由[协议系统](../agreements/CONSENT-REQUIREMENTS.md)管理。商店材料见 [iOS 上架检查清单](../reports/IOS-RELEASE-CHECKLIST.md)。
