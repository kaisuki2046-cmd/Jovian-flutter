# 合盘邀请接线说明

本轮合盘模块交付 Flutter 邀请页面、请求客户端、邀请接口、SQLite 存储和共享报告。集成负责人负责接通账户、社交、应用路由、启动配置和 Android。合盘首页仅在收到 `inviteBindings` 后显示「邀请合盘」和「邀请记录」。可先启用站内，站外等发布配置与真机验收完成后再启用。

## 账户服务

修改 `src/features/account/server/handler.mjs` 及账户所属的授权、归档和注销实现。保留现有 `GET /account/agreements/permission?purpose=synastry.cloud_interpretation`，由合盘用它验证发出请求的会员。返回 AI 授权关闭时仍需返回合法会员身份，供读取邀请和拒绝等操作使用。

新增内网 `POST /account/internal/synastry-invite-eligibility`。仅接受来自服务内网的请求，用 `Authorization: Bearer <SYNASTRY_INVITE_ACCOUNT_KEY>` 做恒定时间比较。拒绝浏览器 Origin，排除出公网代理。批量读取前验证 UUID 和字段长度，限制最多 27 个会员，使用账户已有身份、协议与归档能力。查询成员须根据实际记录分别返回，禁止从请求内容推定授权。

```json
{
  "members": [
    {"id": "<member UUID>"},
    {"id": "<member UUID>", "archive": {"archiveId": "<64 hex>", "snapshotId": "<64 hex>"}}
  ],
  "relationship": {"from": "<member UUID>", "to": "<member UUID>"}
}
```

`archive` 和 `relationship` 独立可选。返回体按请求中的每个 ID 明确返回一条记录，包含已注销或不存在的账号。以下为字段示意。

```json
{
  "members": [
    {"id": "<member UUID>", "exists": true, "eligible": true, "aiAllowed": true, "displayName": "公开昵称"},
    {"id": "<member UUID>", "exists": true, "eligible": true, "aiAllowed": false, "displayName": "公开昵称",
     "archive": {"archiveId": "<64 hex>", "snapshotId": "<64 hex>", "chart": {}}}
  ],
  "relationship": {"following": true, "blocked": false}
}
```

- `exists` 表示账号仍存在。查询故障返回 5xx，避免把临时错误当成账号注销。 `eligible` 表示账号已完成会员设置、满足当前协议。 `aiAllowed` 复用账户的 `synastry.cloud_interpretation` 判定。删除或关闭已确认的合盘 AI 权限后，邀请服务会在下一次详情查看、生成前复核或发布前复核时将记录标记为撤回并清除数据。
- 只有请求归档时才返回 `archive`。按该会员的归档所有权和确切归档版本读取，并用 `projectSynastrySnapshot(record, false)` 取得三术投影。 `chart` 填入其 `snapshot`。版本不符、命盘不完整或无归档时省略 `archive`。当前端点的 `snapshotId` 等于归档 ID。合盘选中时会校验并固化精简盘面，以后生成使用已选版本。
- 站内创建时按双方当前关系核验 `following` 和任一方向的 `blocked`，读取社交所属公开服务或双方认可的服务端契约。 `displayName` 只使用公开昵称，不传手机号、邮箱、出生资料或会话令牌。
- 账号注销提交后可靠通知合盘内部 `POST /synastry/invitations/internal/account-deleted`，凭同一个服务间 key，正文 `{"member":"<member UUID>"}`。接口可重复调用并返回 200。通知应失败重试。该接口立即清除参与记录中的盘面、报告、依据及待处理申请，并取消当前合盘进程内尚在执行的请求。报告读取仍会再次验证存在性。公网代理不得暴露该路径。

## Flutter 装配与消息

在 `src/bootstrap/synastry.dart` 装配，并在 `src/app/main.dart` 中现有 `SynastryPage` 创建处传入。

```dart
final api = SynastryInvitationApi(
  JsonHttpClient(base: inviteApiBase, client: credentialedClient),
  memberId: () => account.memberId,
  readNativeSession: kIsWeb ? null : account.readNativeSession,
);
final bindings = SynastryInviteBindings(
  gateway: api,
  sessionChanges: account,
  memberId: () => account.memberId,
  loadFollowing: loadFollowing,
  loadArchives: loadOwnCompleteArchives,
  sendDirect: sendDirect,
  openSignIn: openSignIn,
  openAiSettings: openAiSettings,
  externalOrigin: verifiedPublicOrigin,
  shareExternal: androidSystemShare,
);
// SynastryPage(..., inviteBindings: bindings)
```

- 复用现有 Flutter `createCredentialedClient()`、`serviceEndpoint()`、`configureSynastryChart()` 和出生地点目录。Web 用账户 Cookie，Android 用账户的 `X-Account-Session`。装配层管理 HTTP 客户端生命周期，账户切换时清除按用户缓存的归档和关注分页。报告页只在模块内存显示报告。
- `loadArchives` 返回本人全部可用的完整命盘候选，映射为 `SynastryInviteArchive(archiveId:, snapshotId:, label:)`。可用 `account.reports.list(owner, ReportKind.destiny, before: ...)` 翻页，再从账户公开端点 `/account/synastry-chart-snapshots/{snapshotId}` 取明确版本，筛掉无出生时间和任一术数状态非 `complete` 的记录。当前 Flutter 端只有 latest 快照封装，账户负责人可补指定版本的公开方法。没有符合条件的条目返回空列表，界面会允许手填。回调发出和返回时都以捕获的当前账号校验归属。
- `loadFollowing(cursor)` 从当前会员的 `SocialController.forMember(account, id).list(SocialList.following)` 或等价分页公开入口读，映射 `id/name` 和 `nextCursor`。如现有分页器隐藏游标，由社交负责人补公开分页读取。 `sendDirect(recipientId, body, nonce)` 读取目标本人社交资料，用 `openDirectChat(profile)` 找到会话，然后 `sendMessage(thread.id, body: body, nonce: nonce)`。合盘传入同一个邀请 UUID 作为重试 nonce。账户变化后不继续发送。
- 在 `src/features/social/view/message_thread_page.dart` 的消息正文渲染处调用 `SynastryInviteLink.fromMessage(message.body)`。只解析完全匹配的通用文案和 `jovian://synastry/invite/<UUID>` 两行。识别后显示「查看合盘邀请」并回调到应用路由。现有活动邀请和普通消息使用原有渲染。若社交板块希望避免直接依赖合盘，请从 `src/app` 注入正文解析和点击回调。邀请消息不携带对方盘面、出生资料、报告内容或站外凭证。
- `openSignIn` 打开已有账户登录入口，完成后保留原本的合盘邀请路由。 `openAiSettings` 打开 `AccountPrivacyPage(onlyAiPermissions: true, ...)` 对应入口，返回后合盘刷新授权。系统级 AI 授权与邀请中的单次授权分两步确认。
- 在 `src/app/app_navigation.dart` 的 `JovianLocation`、路由解析与还原中接入邀请目标。站内消息直接传 `SynastryInviteLink`，Android 深链用 `SynastryInviteLink.parse(uri.toString(), externalOrigin: verifiedPublicOrigin)`。向应用导航栈加入 `SynastryInvitationsPage(bindings: ..., loadPlaces: ..., calculate: ..., link: ...)`，保留登录期间的目标，区分冷启动、已有窗口内跳转和重复链接。Web 公网路径应展示 `SynastryInviteLanding`；已登录 Web 用户合盘页「粘贴邀请链接」也可识别同一个域名，其页面会提示转到 Android 提交接受申请。

## Android、外链与部署

- 在 `android/app/src/main/java/com/jovian/preview/MainActivity.java` 用原生平台通道接 `shareExternal`。只接受已配置域名的 HTTPS 邀请 URL，使用 `ACTION_SEND`、`text/plain`、`Intent.EXTRA_TEXT` 和 `Intent.createChooser`。分享内容就是同一条 HTTPS 邀请链接。Web 按钮由合盘页调用 Flutter Clipboard。[Android 分享文档](https://developer.android.com/training/sharing/send?hl=zh-cn)
- 为实际安装包的 `android/app/src/main/AndroidManifest.xml` 增加含 `VIEW`、`DEFAULT`、`BROWSABLE`、`android:autoVerify="true"` 的过滤器，限定实际 HTTPS 主机和 `/invites/synastry/` 路径。在 `/.well-known/assetlinks.json` 放发布包名及发布签名 SHA-256。开发版若走同一测试域名，需要它的实际包名和签名记录。使用合并后的 Manifest 检查 Flutter 的默认路由与自建通道只消费一次同一链接。[Android App Links 验证](https://developer.android.com/training/app-links/verify-applinks) · [域名关联配置](https://developer.android.com/training/app-links/configure-assetlinks)
- 公网 GET `/invites/synastry/<token>` 映射到公开落地页。由 Web 宿主把原始 HTTPS URL、正式安装地址与实际打开回调传给 `SynastryInviteLanding`。已验证的系统链接负责优先唤起 App。微信、QQ 内对跳转的限制可能拦截回调，页面提供系统浏览器提示、复制链接和安装入口。公开页面及预览只显示通用文案与邀请链接，不请求已登录 API 或显示参与者资料。对落地页设置 `Referrer-Policy: no-referrer`，代理日志和分析工具不记录完整凭证。安装后重新点原链接或在合盘粘贴。
- 在 `Start-web.cmd` 与 `.env.example` 声明下列配置。现有合盘服务由 `src/features/synastry/server/summary.mjs` 启动，监听 `SYNASTRY_PORT`。 `/health` 继续表示既有解读配置。前端测试用 Web origin 需是账户服务允许的 Cookie origin。生产服务建议将邀请 API 与已登录的 Web 放在同站，并限制 CORS 和代理路径。

| 配置 | 用途 |
| --- | --- |
| `SYNASTRY_INVITE_ACCOUNT_KEY` | 两个服务共享的随机密钥，至少 32 个非空白字符。缺省时邀请 API 关闭。只从服务端注入 |
| `SYNASTRY_INVITE_ACCOUNT_URL` | 内网账户校验地址，缺省为当前账户服务本机端口 |
| `SYNASTRY_INVITE_DB` | 默认 `.local/synastry-invitations.sqlite`。挂载持久磁盘并纳入授权数据清除时的备份保留策略 |
| `SYNASTRY_INVITE_WEB_ORIGINS` | 生产额外允许的 Web origins，逗号分隔。现有 localhost 开发规则继续使用 |
| `SYNASTRY_INVITE_PUBLIC_ORIGIN` | 正式或测试 HTTPS origin。未设置时站外创建关闭，Flutter 的 `externalOrigin` 同时留空 |
| `SYNASTRY_INVITE_SIGNING_KEY` | 站外邀请专用随机签名密钥，至少 32 字符。启用站外时必填，跨重启保持一致并独立于账户服务 key |

## 合盘邀请 HTTP 契约

根路径 `/synastry/invitations`。请求结果使用 JSON、`Cache-Control: no-store`。除内部注销通知之外，调用使用现有会员会话，并用 `X-Synastry-Member` 指定页面当前的预期会员 ID 以防跨标签页换号。服务端以会话得到的会员为准，ID 不一致返回 401。每次详情读取都按当前身份重新授权，记录列表不含正文或依据。站外接受申请只走原生会话传输。原生会话目前识别为验证过的 Android 会话头和无浏览器 Origin，若后续增加其他原生端，应由账户明确区分平台。

| 方法与路径 | 请求字段和结果 |
| --- | --- |
| POST 根路径 | `{channel: "direct" 或 "external", recipient?: "<UUID>", chart: <已确认选择>}`，返回邀请详情 |
| GET 根路径 | 可选 `cursor`，返回 `{items, nextCursor?}`，每页 30 条 |
| GET `/{id}` | 参与者或有效申请者可读取详情。已打开报告的页面用 `?stateOnly=1` 复核访问，不重复下载正文 |
| POST `/link/detail`、`/link/claim`、`/link/decline` | `{token}`，站外预览、提交或撤回申请。凭证放正文，不放 API 请求 URL。详情可传 `stateOnly: true` |
| POST `/{id}/accept`、`decline`、`cancel` | 正文 `{}`，同意站内邀请、拒绝或取消 |
| POST `/{id}/approve` | `{candidate: "<UUID>"}`，发起方确认一名站外申请人 |
| POST `/{id}/chart` | `{type: "archive", archiveId, snapshotId, consent: true}` 或 `{type: "manual", chart, consent: true}` |
| POST `/{id}/authorize` | `{consent: true}`，独立确认本次 AI 授权 |
| POST `/{id}/generate`、`revoke` | 正文 `{}`，发起方启动生成或任一方撤回。生成返回当前状态，详情轮询结果 |

详情状态为 `pending`、`active`、`generating`、`ready`、`declined`、`cancelled`、`expired`、`revoked`；站外失效链接还可能得到通用 `closed`。报告完成后跨过 24 小时仍可回看。选盘时只固化比较所需字段，不存原生日、出生地、经纬度和大运上下文。完成后移除两方盘面，保留同一份正文及匹配到的解读依据。撤回、注销、取消及过期时清除对应正文、依据、盘面和申请。并发确认与报告发布用 SQLite 版本比较更新，重复生成请求复用当前操作或已发布报告。若上游调用已发出却因超时或进程退出丢失结果，只能标为生成未完成并由发起方重新尝试；模型提供方没有跨进程幂等凭证。

## 集成验收

1. 先配置两个虚构会员以及开发服务，关闭公网站外入口。用 Web 和 Android 各跑站内发起、预览发私信、接收、拒绝、本人完整档案选择、无档手填、分别授权、生成一次以及双方回看。验证切换账号后报告立即隐藏，第三方打开消息链接不能接受，取消/过期/撤回/注销后服务端无正文和依据。
2. 再在测试 HTTPS 域开启站外，转发同一链接给两个会员。在 Android 登录并申请，验证 Web 无申请入口，发起方并发确认只有一个成功，落选者再点链接显示失效。模拟器检查已安装场景的冷启动、热启动、登录后回到原邀请和手动粘贴。
3. 用正式签名或约定测试签名在 Android 真机验证微信和 QQ 的分享、链接唤起、内置浏览器回退、安装后重新点开与粘贴。对外 HTTPS、真实安装地址和有效签名关联齐备后再放开站外入口。

模块自动化入口为 `node --test src/features/synastry/server/invitations.test.mjs` 和 `flutter test src/features/synastry/test/synastry_invitations_test.dart`。安装 Node 依赖后，`node --test src/features/synastry/server/summary.test.mjs` 可复验从盘面匹配到共享报告的完整流程，测试模型使用固定输出。

当前 Flutter 浏览器测试运行器从仓库根目录的 `test/` 解析测试源码。在临时测试副本内将 `src/` 复制或链接为 `test/src/`，再用下列测试入口运行 `flutter test --platform chrome test/synastry_invitations_qa_test.dart`。发布验收仍使用真实应用路由和会话。

```dart
import 'src/features/synastry/test/synastry_invitations_test.dart' as cases;

void main() => cases.main();
```

本轮 Windows 验证使用临时 Flutter SDK 副本。该 SDK 的 Chrome 测试宿主把 CanvasKit 请求路径转成了 Windows 文件路径，导致资源无法加载。复验时仅在临时副本内让 `flutter_web_platform.dart` 的本地 CanvasKit 路由按 `request.url.path` 匹配，再从 SDK 源码运行测试。项目内无需增加这项工具链改动。
