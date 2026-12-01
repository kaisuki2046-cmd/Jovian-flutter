# 合盘邀请接线说明

合盘模块提供 Android 邀请页、游客参与、邀请接口、SQLite 存储和共享报告。主工作树接入账户、社交、应用路由、启动配置和 Android。Android 合盘首页在配置账户和合盘服务后可从 B 方选择「手动填写」「邀请关注的人」或「发送到第三方平台邀请」，并提供「邀请记录」。公开网页提供邀请预览、App 唤起和下载引导。站外入口由测试域配置启用，微信和 QQ 真机验收后再开放正式域。

## 账户服务

修改部署中实际使用的账户服务（`Start-web.cmd` 当前启动 Node `src/features/account/server/index.mjs`，由 `handler.mjs` 路由）。保留现有 `GET /account/agreements/permission?purpose=synastry.cloud_interpretation`，由合盘验证 Android 会话并取得 `{kind: "member" 或 "guest", id}`。AI 授权关闭时仍需返回合法身份，供读邀请和拒绝等操作使用。

新增内网 `POST /account/internal/synastry-invite-eligibility`。仅接受来自服务内网的请求，用 `Authorization: Bearer <SYNASTRY_INVITE_ACCOUNT_KEY>` 做恒定时间比较。拒绝浏览器 Origin，排除出公网代理。批量读取前验证 UUID、身份类型和字段长度，限制最多 27 个身份。账户按身份记录验证会员或游客，使用当前协议和 AI 权限。

```json
{
  "members": [
    {"id": "<member UUID>", "kind": "member"},
    {"id": "<member UUID>", "kind": "member", "archive": {"archiveId": "<64 hex>", "snapshotId": "<64 hex>"}},
    {"id": "<guest UUID>", "kind": "guest"}
  ],
  "relationship": {"from": "<member UUID>", "to": "<member UUID>"}
}
```

`archive` 和 `relationship` 独立可选，仅适用于会员。返回体按请求中的每个 ID 明确返回一条记录，包含已注销的会员和已结束的游客会话。

```json
{
  "members": [
    {"id": "<member UUID>", "exists": true, "eligible": true, "aiAllowed": true, "displayName": "公开昵称"},
    {"id": "<member UUID>", "exists": true, "eligible": true, "aiAllowed": false, "displayName": "公开昵称",
     "archive": {"archiveId": "<64 hex>", "snapshotId": "<64 hex>", "chart": {}}},
    {"id": "<guest UUID>", "exists": true, "eligible": true, "aiAllowed": true, "expiresAt": 1796025600000}
  ],
  "relationship": {"following": true, "blocked": false}
}
```

- `exists` 表示会员仍存在或游客会话仍有效。有效游客必须返回该会话的 `expiresAt`，使用 Unix 毫秒。注销的会员或已过期、主动退出及被登录替换的游客返回 `exists:false, eligible:false, aiAllowed:false`。查询故障返回 5xx。 `eligible` 包含当前必需协议，会员还须完成账户设置。 `aiAllowed` 复用 `synastry.cloud_interpretation`。游客的合盘昵称来自合盘申请，账户接口只为会员提供公开昵称。
- 只有请求归档时才返回 `archive`。按该会员的归档所有权和确切归档版本读取，并用 `projectSynastrySnapshot(record, false)` 取得三术投影。 `chart` 填入其 `snapshot`。版本不符、命盘不完整或无归档时省略 `archive`。当前端点的 `snapshotId` 等于归档 ID。合盘选中时会校验并固化精简盘面，以后生成使用已选版本。
- 站内创建时按双方当前关系核验 `following` 和任一方向的 `blocked`，读取社交所属公开服务或双方认可的服务端契约。 `displayName` 只使用公开昵称，不传手机号、邮箱、出生资料或会话令牌。
- 账号注销提交后可靠通知合盘内部 `POST /synastry/invitations/internal/account-deleted`，凭同一个服务间 key，正文 `{"member":"<member UUID>"}`。接口可重复调用并返回 200。通知应失败重试。该接口立即清除参与记录中的盘面、报告、依据及待处理申请，并取消当前合盘进程内尚在执行的请求。报告读取仍会再次验证存在性。公网代理不得暴露该路径。
- 游客会话结束或登录、注册替换游客时，可靠通知 `POST /synastry/invitations/internal/guest-ended`，同一个服务间 key，正文 `{"guest":"<guest UUID>"}`。接口可重试。它清除该游客的未确认申请，关闭已确认但尚未完成的邀请并中断生成。已完成时保留发起方的回看权限。游客过期也由账户会话校验和合盘记录中的有效期处理。游客主动撤回经邀请的 `revoke` 接口，应在结束会话之前完成。

## Flutter 装配与消息

在 `src/bootstrap/synastry.dart` 装配，并在 `src/app/main.dart` 中现有 `SynastryPage` 创建处传入。

```dart
SynastryInviteIdentity? currentIdentity() {
  final session = account.authorizedSession;
  if (account.sessionChanging || session == null) return null;
  return (id: session.id, guest: session.kind == AccountKind.guest);
}

final api = SynastryInvitationApi(
  JsonHttpClient(base: inviteApiBase, client: nativeHttpClient),
  currentIdentity: currentIdentity,
  readNativeSession: account.readNativeSession,
);
final bindings = SynastryInviteBindings(
  gateway: api,
  sessionChanges: account,
  currentIdentity: currentIdentity,
  loadFollowing: loadFollowing,
  loadArchives: loadOwnCompleteArchives,
  sendDirect: sendDirect,
  openSignIn: openSignIn,
  openGuest: enterGuestOnInvite,
  openAiSettings: openAiSettings,
  externalOrigin: verifiedPublicOrigin,
  shareExternal: androidShareText,
);
// SynastryPage(..., inviteBindings: bindings)
```

- Android 复用账户原生会话、`serviceEndpoint()`、`configureSynastryChart()` 和出生地点目录。装配层管理 HTTP 客户端生命周期，身份切换时清除按用户缓存的归档和关注分页。报告页只在模块内存显示。Web 宿主组合独立的预览组件即可。
- `loadArchives` 用 `account.reports.list(owner, ReportKind.destiny, before: ...)` 翻页，再用 `account.reports.synastrySnapshot(owner, snapshotId: ...)` 取确切版本，筛掉无出生时间和任一术数状态非 `complete` 的记录。没有符合条件的条目时可手填。回调发出和返回时均检查当前账号。
- `loadFollowing(cursor)` 用当前会员的 `SocialController.listPage(SocialList.following, before: cursor)` 读取分页。`sendDirect` 读取目标公开资料，打开单聊并发送。将同一邀请 UUID 的 16 字节编码为社交 API 接受的 22 字符 base64url nonce，重试发送复用同一个键。账户变化后不继续发送。
- 在 `src/features/social/view/message_thread_page.dart` 的消息正文渲染处调用 `SynastryInviteLink.fromMessage(message.body)`。只解析完全匹配的通用文案和 `jovian://synastry/invite/<UUID>` 两行。识别后显示「查看合盘邀请」并回调到应用路由。现有活动邀请和普通消息使用原有渲染。若社交板块希望避免直接依赖合盘，请从 `src/app` 注入正文解析和点击回调。邀请消息不携带对方盘面、出生资料、报告内容或站外凭证。
- `openSignIn` 打开已有账户登录入口。 `enterGuestOnInvite` 打开已有游客流程，用当前协议与明确确认建立 `AuthMethod.guest` 会话，并返回原邀请页。已有有效游客会话直接复用。 `openAiSettings` 打开 `AccountPrivacyPage(onlyAiPermissions: true, ...)`，返回后刷新。账户的合盘 AI 开关与邀请单次 AI 授权保留两步。
- 在 `src/app/app_navigation.dart` 接入邀请目标。站内消息直接传 `SynastryInviteLink`，Android 深链用 `SynastryInviteLink.parse(uri.toString(), externalOrigin: verifiedPublicOrigin)`。导航到 `SynastryInvitationsPage(bindings: ..., loadPlaces: ..., calculate: ..., link: ...)`。登录和游客流程期间保留同一目标，冷启动、热启动、重复 Intent 都复用同一套导航。退出或切换会话时，界面清除旧会话内容。

## Android、外链与部署

- 接入 `shareExternal(String text)`，合盘会传入完整的两行消息。第一行是「我邀请你一起合盘，点这里查看邀请。」，第二行是通过邀请域名校验的 HTTPS 链接。原生侧用 `ACTION_SEND`、`text/plain`，把整个字符串写入同一个 `Intent.EXTRA_TEXT`，再调用 `Intent.createChooser` 打开系统分享面板。用户在面板选 App，再在目标 App 选联系人并发送。取消后可从原邀请详情再次分享。[Android 分享文档](https://developer.android.com/training/sharing/send?hl=zh-cn)
- 为实际安装包的 `android/app/src/main/AndroidManifest.xml` 增加含 `VIEW`、`DEFAULT`、`BROWSABLE`、`android:autoVerify="true"` 的过滤器，限定实际 HTTPS 主机和 `/invites/synastry/` 路径。在 `/.well-known/assetlinks.json` 放发布包名及发布签名 SHA-256。开发版若走同一测试域名，需要它的实际包名和签名记录。使用合并后的 Manifest 检查 Flutter 的默认路由与自建通道只消费一次同一链接。[Android App Links 验证](https://developer.android.com/training/app-links/verify-applinks) · [域名关联配置](https://developer.android.com/training/app-links/configure-assetlinks)
- 公网 GET `/invites/synastry/<token>` 映射到公开落地页。由 Web 宿主把原始 HTTPS URL、正式安装地址与实际打开回调传给 `SynastryInviteLanding`。已验证的系统链接负责优先唤起 App。微信、QQ 内对跳转的限制可能拦截回调，页面提供系统浏览器提示、复制链接和安装入口。公开页面及预览只显示通用文案与邀请链接，不请求已登录 API 或显示参与者资料。对落地页设置 `Referrer-Policy: no-referrer`，代理日志和分析工具不记录完整凭证。安装后重新点原链接或在合盘粘贴。
- 在开发服务启动配置与 `.env.example` 声明下列配置。现有合盘服务由 `src/features/synastry/server/summary.mjs` 启动，监听 `SYNASTRY_PORT`。ApkStart 开发包使用其现有的服务访问方式连接账户和合盘服务。合盘邀请 API 使用 Android 会话，公网落地页独立提供预览与下载。

| 配置 | 用途 |
| --- | --- |
| `SYNASTRY_INVITE_ACCOUNT_KEY` | 两个服务共享的随机密钥，至少 32 个非空白字符。缺省时邀请 API 关闭。只从服务端注入 |
| `SYNASTRY_INVITE_ACCOUNT_URL` | 内网账户校验地址，缺省为当前账户服务本机端口 |
| `SYNASTRY_INVITE_SERVICE_URL` | 账户服务的内网注销通知地址，缺省为当前合盘服务本机端口 |
| `SYNASTRY_INVITE_DB` | 默认 `.local/synastry-invitations.sqlite`。挂载持久磁盘并纳入授权数据清除时的备份保留策略 |
| `SYNASTRY_INVITE_PUBLIC_ORIGIN` | 正式或测试 HTTPS origin。未设置时站外创建关闭，Flutter 的 `externalOrigin` 同时留空 |
| `SYNASTRY_INVITE_SIGNING_KEY` | 站外邀请专用随机签名密钥，至少 32 字符。启用站外时必填，跨重启保持一致并独立于账户服务 key |
| `SYNASTRY_INVITE_INSTALL_URL` | 站外落地页的正式安装入口，使用完整 HTTPS URL |

`Start-web.cmd` 同时注入两个实际选取的本机端口。如果没有配置账户服务 key，启动器生成仅供该次开发会话使用的服务间 key。三个内部端点只接受回环连接，生产代理须排除这些路径。合盘服务响应启动器的本机 `OPTIONS` 探活，浏览器预检和业务请求仍返回 `403`。Flutter 构建只接收公开值 `SYNASTRY_INVITE_ENABLED`、`SYNASTRY_INVITE_PUBLIC_ORIGIN` 和 `SYNASTRY_INVITE_INSTALL_URL`。需要关闭客户端入口时将 `SYNASTRY_INVITE_ENABLED` 设为 `false`。Android Gradle 从同一个公开 origin 构建 Manifest 和分享白名单，Flutter 默认深链只接收一次系统交付。公网宿主仍需配置静态路由、响应头和签名关联。

## 合盘邀请 HTTP 契约

根路径 `/synastry/invitations`。请求结果使用 JSON、`Cache-Control: no-store`。业务调用使用 Android 原生 `X-Account-Session`，请求带 `X-Synastry-Actor: member:<uuid>` 或 `guest:<uuid>`。服务端从账户服务验证会话，类型或 ID 不一致返回 401。浏览器 Origin 请求返回 403。会员可创建邀请、确认参与者或发起生成；游客只能操作自己参与的站外邀请。记录列表只返回状态和基本元数据。

| 方法与路径 | 请求字段和结果 |
| --- | --- |
| POST 根路径 | `{channel: "direct" 或 "external", recipient?: "<UUID>", chart: <已确认选择>}`，返回邀请详情 |
| GET 根路径 | 可选 `cursor`，返回 `{items, nextCursor?}`，每页 30 条 |
| GET `/{id}` | 参与者或有效申请者可读取详情。已打开报告的页面用 `?stateOnly=1` 复核访问，不重复下载正文 |
| POST `/link/detail`、`/link/claim`、`/link/decline` | `{token}` 用于 App 内预览、提交或撤回申请。游客提交时另传 `nickname` 和 `chart: {type: "manual", chart, consent: true}`。详情支持 `stateOnly: true` |
| POST `/{id}/accept`、`decline`、`cancel` | 正文 `{}`，同意站内邀请、拒绝或取消 |
| POST `/{id}/approve` | `{candidate: "<UUID>"}`，发起方确认一名站外申请人 |
| POST `/{id}/chart` | `{type: "archive", archiveId, snapshotId, consent: true}` 或 `{type: "manual", chart, consent: true}` |
| POST `/{id}/authorize` | `{consent: true}`，游客需额外确认 `retainForOwner: true` |
| POST `/{id}/generate`、`revoke` | 正文 `{}`，发起方启动生成或任一方撤回。生成返回当前状态，详情轮询结果 |

详情状态为 `pending`、`active`、`generating`、`ready`、`declined`、`cancelled`、`expired`、`revoked` 和 `closed`。申请仅保存昵称和最少盘面字段；其他申请在确认参与者后清除。发布后移除双方盘面，保留正文与依据。游客仍在原会话时可读取和撤回，会话结束后只有发起方继续访问已完成的报告。24 小时过期适用于未完成邀请。并发确认与发布使用 SQLite 版本更新，重复生成复用当前操作或已发布报告。模型调用失败时，发起方可重试尚未完成的生成。

## 集成验收

1. 在 ApkStart 用开发 APK、开发服务和隔离的发起方／受邀方会话核对 B 方的三个入口。运行站内邀请与拒绝、站外深链冷启动和热启动、手动粘贴、游客填资料、发起方确认及双方独立授权。测试域给开发包签名配置 `assetlinks.json` 后再核对系统自动唤起。
2. 转发同一链接给另一受邀者，确认只能选中一人。验证游客在会话内撤回会关闭双方报告，已完成后退出游客体验时发起方仍可读，生成过程中退出则不会发布。公开网页只做预览、打开 App、下载和复制入口的冒烟检查。
3. 正式开放前，在 Android 真机分别验证微信和 QQ 是否出现在系统分享面板、选好友后是否保留两行消息、收件人点链接能否查看邀请页，以及网页能否唤起 App 或引导下载。同时验证在合盘页粘贴完整邀请文字或单独的链接。使用实际发布包名、签名、HTTPS 域名和安装地址。

模块自动化入口为 `node --test src/features/synastry/server/invitations.test.mjs` 和 `flutter test src/features/synastry/test/synastry_invitations_test.dart`。安装 Node 依赖后，`node --test src/features/synastry/server/summary.test.mjs` 可复验从盘面匹配到共享报告的完整流程，测试模型使用固定输出。
