# 合盘邀请接线说明

合盘模块提供移动端邀请页、游客参与、邀请接口、SQLite 存储和共享报告。主工作树接入账户、社交、应用路由、启动配置和移动端系统分享。Android 和 iOS 在配置账户和合盘服务后可从 B 方选择「手动填写」「邀请关注的人」或「发送到第三方平台邀请」，并提供「邀请记录」。公开网页提供邀请预览、App 唤起和下载安装引导。站外入口由公开域配置启用，按系统和分享平台分别验收实际发送与接收行为。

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
  shareExternal: nativeShareText,
);
// SynastryPage(..., inviteBindings: bindings)
```

- Android 和 iOS 复用账户原生会话、`serviceEndpoint()`、`configureSynastryChart()` 和出生地点目录。装配层管理 HTTP 客户端生命周期，身份切换时清除按用户缓存的归档和关注分页。报告页只在模块内存显示。Web 宿主组合独立的预览组件即可。
- `loadArchives` 用 `account.reports.list(owner, ReportKind.destiny, before: ...)` 翻页，再用 `account.reports.synastrySnapshot(owner, snapshotId: ...)` 取确切版本，筛掉无出生时间和任一术数状态非 `complete` 的记录。没有符合条件的条目时可手填。回调发出和返回时均检查当前账号。
- `loadFollowing(cursor)` 用当前会员的 `SocialController.listPage(SocialList.following, before: cursor)` 读取分页。`sendDirect` 读取目标公开资料，打开单聊并发送。将同一邀请 UUID 的 16 字节编码为社交 API 接受的 22 字符 base64url nonce，重试发送复用同一个键。账户变化后不继续发送。
- 在 `src/features/social/view/message_thread_page.dart` 的消息正文渲染处调用 `SynastryInviteLink.fromMessage(message.body)`。只解析完全匹配的通用文案和 `jovian://synastry/invite/<UUID>` 两行。识别后显示「查看合盘邀请」并回调到应用路由。现有活动邀请和普通消息使用原有渲染。若社交板块希望避免直接依赖合盘，请从 `src/app` 注入正文解析和点击回调。邀请消息不携带对方盘面、出生资料、报告内容或站外凭证。
- `openSignIn` 打开已有账户登录入口。 `enterGuestOnInvite` 打开已有游客流程，用当前协议与明确确认建立 `AuthMethod.guest` 会话，并返回原邀请页。已有有效游客会话直接复用。 `openAiSettings` 打开 `AccountPrivacyPage(onlyAiPermissions: true, ...)`，返回后刷新。账户的合盘 AI 开关与邀请单次 AI 授权保留两步。
- 在 `src/app/app_navigation.dart` 接入邀请目标。站内消息直接传 `SynastryInviteLink`，Android App Links 和 iOS Universal Links 用 `SynastryInviteLink.parse(uri.toString(), externalOrigin: verifiedPublicOrigin)`。导航到 `SynastryInvitationsPage(bindings: ..., loadPlaces: ..., calculate: ..., link: ...)`。登录和游客流程期间保留同一目标，冷启动、热启动及重复打开复用同一套导航。退出或切换会话时，界面清除旧会话内容。
- 未登录从站外链接进入时，邀请首页保留登录与游客入口，隐藏邀请页的返回按钮并拦截系统返回。从该页开始登录或进入游客后，新多人邀请继续保持在邀请流程直至结果。登录、授权和填写子页可回到邀请的上一环节。链接失效、撤回、无法读取或报告完成后允许离开。关闭 App 后需重新点原链接，从同一有效身份找回已提交记录。

## 移动端分享、外链与部署

- 接入 `shareExternal(String text)`，合盘会传入完整的两行消息。第一行是「我邀请你一起合盘，点这里查看邀请。」，第二行是通过邀请域名校验的 HTTPS 链接。原生侧用 `ACTION_SEND`、`text/plain`，把整个字符串写入同一个 `Intent.EXTRA_TEXT`，再调用 `Intent.createChooser` 打开系统分享面板。用户在面板选 App，再在目标 App 选联系人并发送。取消后可从原邀请详情再次分享。[Android 分享文档](https://developer.android.com/training/sharing/send?hl=zh-cn)
- 为实际安装包的 `android/app/src/main/AndroidManifest.xml` 增加含 `VIEW`、`DEFAULT`、`BROWSABLE`、`android:autoVerify="true"` 的过滤器，限定实际 HTTPS 主机和 `/invites/synastry/` 路径。在 `/.well-known/assetlinks.json` 放发布包名及发布签名 SHA-256。开发版若走同一测试域名，需要它的实际包名和签名记录。使用合并后的 Manifest 检查 Flutter 的默认路由与自建通道只消费一次同一链接。[Android App Links 验证](https://developer.android.com/training/app-links/verify-applinks) · [域名关联配置](https://developer.android.com/training/app-links/configure-assetlinks)
- iOS 注册同一个 `jovian/synastry_invite` 通道。通过校验的两行邀请文本交给 `UIActivityViewController`，iPad 使用弹出框展示。UIKit 只负责打开面板，Flutter 继续负责邀请状态和文案。Universal Links 由 iOS 交给 Flutter 的场景和既有路由。[Apple 系统分享](https://developer.apple.com/documentation/uikit/uiactivityviewcontroller) · [Apple Universal Links](https://developer.apple.com/documentation/xcode/supporting-universal-links-in-your-app)
- iOS 真机测试包在 Xcode 的 Runner 目标或构建配置中，将 `JOVIAN_RUNNER_ENTITLEMENTS` 设为 `Runner/Runner-SynastryInvites.entitlements`，`JOVIAN_SYNASTRY_INVITE_HOST` 设为与 `SYNASTRY_INVITE_PUBLIC_ORIGIN` 一致的主机名。项目默认保留通用签名文件。测试签名须允许 Associated Domains。HTTPS 宿主以 `application/json` 无重定向地提供 `/.well-known/apple-app-site-association`，其中 `appIDs` 使用实际签名的应用标识与 Bundle ID，`components` 限定 `/invites/synastry/*`。例如 `{"applinks":{"details":[{"appIDs":["APP_ID_PREFIX.com.jovian.preview"],"components":[{"/":"/invites/synastry/*"}]}]}}`。[Apple 域名关联](https://developer.apple.com/documentation/xcode/supporting-associated-domains)
- 公网 GET `/invites/synastry/<token>` 映射到公开落地页。由 Web 宿主把原始 HTTPS URL、正式安装地址与实际打开回调传给 `SynastryInviteLanding`。已验证的系统链接负责优先唤起 App。微信、QQ 内对跳转的限制可能拦截回调，页面提供系统浏览器提示、复制链接和安装入口。公开页面及预览只显示通用文案与邀请链接，不请求已登录 API 或显示参与者资料。对落地页设置 `Referrer-Policy: no-referrer`，代理日志和分析工具不记录完整凭证。安装后重新点原链接或在合盘粘贴。
- 测试邀请页的 `SYNASTRY_INVITE_INSTALL_URL` 使用与测试服务匹配的签名 APK 下载地址。iOS 的 `SYNASTRY_INVITE_IOS_INSTALL_URL` 可在 Web 构建时通过 `--dart-define` 传入团队的 HTTPS 测试分发地址。iOS 浏览器显示对应安装入口和复制提示，因为 Safari 中同域跳转可能留在网页。未配置 iOS 分发地址时显示发布状态。Android 保留现有打开和下载按钮。站外仍发送文字和链接，微信或 QQ 中的打开表现按真机记录。[Apple 链接诊断](https://developer.apple.com/documentation/technotes/tn3155-debugging-universal-links)
- 下列配置分别由开发服务、Flutter 构建和公网宿主注入。现有合盘服务由 `src/features/synastry/server/summary.mjs` 启动，监听 `SYNASTRY_PORT`。ApkStart 开发包使用其现有的服务访问方式连接账户和合盘服务。合盘邀请 API 使用原生移动端会话，公网落地页独立提供预览与下载。

| 配置 | 用途 |
| --- | --- |
| `SYNASTRY_INVITE_ACCOUNT_KEY` | 两个服务共享的随机密钥，至少 32 个非空白字符。缺省时邀请 API 关闭。只从服务端注入 |
| `SYNASTRY_INVITE_ACCOUNT_URL` | 内网账户校验地址，缺省为当前账户服务本机端口 |
| `SYNASTRY_INVITE_SERVICE_URL` | 账户服务的内网注销通知地址，缺省为当前合盘服务本机端口 |
| `SYNASTRY_INVITE_DB` | 默认 `.local/synastry-invitations.sqlite`。挂载持久磁盘并纳入授权数据清除时的备份保留策略 |
| `SYNASTRY_INVITE_PUBLIC_ORIGIN` | 正式或测试 HTTPS origin。未设置时站外创建关闭，Flutter 的 `externalOrigin` 同时留空 |
| `SYNASTRY_INVITE_SIGNING_KEY` | 站外邀请专用随机签名密钥，至少 32 字符。启用站外时必填，跨重启保持一致并独立于账户服务 key |
| `SYNASTRY_INVITE_INSTALL_URL` | 站外落地页的 Android 安装入口，使用完整 HTTPS URL |
| `SYNASTRY_INVITE_IOS_INSTALL_URL` | 站外落地页的可选 iOS 安装入口，使用完整 HTTPS URL |

`Start-web.cmd` 同时注入两个实际选取的本机端口。如果没有配置账户服务 key，启动器生成仅供该次开发会话使用的服务间 key。三个内部端点只接受回环连接，生产代理须排除这些路径。合盘服务响应启动器的本机 `OPTIONS` 探活，浏览器预检和业务请求仍返回 `403`。Flutter 构建接收公开开关、邀请 origin 和安装地址。需要关闭客户端入口时将 `SYNASTRY_INVITE_ENABLED` 设为 `false`。Android Gradle 从同一个公开 origin 构建 Manifest 和分享白名单，Flutter 默认深链只接收一次系统交付。公网宿主仍需配置静态路由、响应头和签名关联。

## 合盘邀请 HTTP 契约

根路径 `/synastry/invitations`。请求结果使用 JSON、`Cache-Control: no-store`。Android 和 iOS 共用原生 `X-Account-Session`，请求带 `X-Synastry-Actor: member:<uuid>` 或 `guest:<uuid>`。服务端从账户服务验证会话，类型或 ID 不一致返回 401。浏览器 Origin 请求返回 403。会员可创建邀请，旧邀请由发起方确认和生成。游客只能操作自己参与的站外邀请。记录列表只返回状态和基本元数据。

| 方法与路径 | 请求字段和结果 |
| --- | --- |
| POST 根路径 | `{channel: "share", chart: <已确认选择>, aiConsent: true}` 创建多人分享，返回 `channel: "external", shareLink: true`。原 `direct` 和 `external` 创建协议继续可用 |
| GET 根路径 | 可选 `cursor`，返回 `{items, nextCursor?}`，每页 30 条 |
| GET `/{id}` | 参与者或有效申请者可读取详情。已打开报告的页面用 `?stateOnly=1` 复核访问，不重复下载正文 |
| POST `/link/detail`、`/link/claim`、`/link/decline` | `{token}` 用于 App 内预览、提交或撤回旧申请。多人分享首次提交另带 `chart: {type: "manual", chart, consent: true}` 和 `aiConsent: true`，游客另带 `nickname` 和 `retainForOwner: true`。详情支持 `stateOnly: true` |
| POST `/{id}/accept`、`decline`、`cancel` | 正文 `{}`，同意站内邀请、拒绝或取消 |
| POST `/{id}/approve` | `{candidate: "<UUID>"}`，发起方确认一名站外申请人 |
| POST `/{id}/chart` | `{type: "archive", archiveId, snapshotId, consent: true}` 或 `{type: "manual", chart, consent: true}` |
| POST `/{id}/authorize` | `{consent: true}`，游客需额外确认 `retainForOwner: true` |
| POST `/{id}/generate`、`revoke` | 正文 `{}`。旧邀请由发起方启动生成，多人分享已提交的接收者可对自己的失败记录重试。双人记录任一方可撤回。生成返回当前状态，详情轮询结果 |

详情状态为 `pending`、`active`、`generating`、`ready`、`declined`、`cancelled`、`expired`、`revoked` 和 `closed`。多人分享保存已授权的固定盘面和独立凭证。预览时再次检查当前账户权限。首次提交在后端复核双方身份、合盘 AI 权限和本次授权后保存一条 `sharedPair: true` 的双人记录并启动现有报告生成。打开链接、刷新和重复提交只读取当前接收者的记录。双人记录按 ID 读取时仅对应两人可访问。参与者可在「邀请记录」按对方称呼分别打开报告。生成仍使用现有模型、审核和并发上限。发布后移除该双人记录的两份盘面，保留正文与依据。游客仍在原会话时可读取和撤回，会话结束后只有发起方继续访问已完成报告。

合盘服务每个进程同时生成最多两份报告，普通合盘和邀请合盘共用额度。额度占满时原邀请记录回到 `active`，返回 `generationFailed: true` 和 `generationBusy: true`。接收者可稍后点击「刷新并重试」，通过原记录发起生成。刷新详情和自动轮询仍只读，资料保留在原记录，其他生成错误继续显示通用重试状态。

分享自创建起 24 小时内可接受，`/{id}/cancel` 停止接受新提交并清除发起者的分享盘面。已提交的双人记录按提交起的 24 小时独立完成、重试和逐份撤回。账号注销及账户合盘 AI 授权撤回适用现有清理和读取复核。站内邀请和旧链接继续使用原有状态和授权规则。

SQLite 启动时在现有 `invites` 表建立局部唯一索引，使用 `data.shareId` 与 `recipient` 唯一定位双人记录。创建双人记录时以同一条写入校验分享仍有效以及版本匹配，防止并发提交或停止分享期间重复落库。旧行没有 `shareId`，沿用旧数据和协议，无需手工迁移。部署时先更新合盘服务，再分发使用 `channel: "share"` 的 APK。老版 Android 可继续处理旧链接，多人分享需要新版 Android 才能填写资料和授权。

## 集成验收

1. 使用隔离测试身份和虚构资料验证一条链接对应两条独立记录。同一接收者并发提交或重开链接回到同一记录。核对授权、失效、数据隔离、失败重试、游客会话结束以及旧链接和站内邀请。
2. 用同版本的测试服务运行真实 AI，核对发起人离线时接收者仍可完成，并从「邀请记录」回看两份独立报告。公开网页只提供预览、打开 App、下载和复制入口。
3. 用含新改动的 APK 和匹配包名、签名及域名关联的 HTTPS 测试域，在 Android 真机分别验证微信、QQ、抖音。记录平台是否出现在分享面板、发送后是否保留可点链接、是否打开独立邀请页以及收到链接后能否完成报告。同时验证冷启动、热启动和手动粘贴。
4. 在 macOS 上先用 Xcode 和 iOS 模拟器复验移动端邀请页、系统分享面板和粘贴入口。再用签名测试包和已部署的域名关联文件，在 iPhone 实测冷启动、热启动、未登录后继续提交，以及 Android 与 iPhone 互发同一域的邀请链接。微信、QQ 内打开效果以真机记录为准。

模块自动化入口为 `node --test src/features/synastry/server/invitations.test.mjs` 和 `flutter test src/features/synastry/test/synastry_invitations_test.dart`。安装 Node 依赖后，`node --test src/features/synastry/server/summary.test.mjs` 可复验从盘面匹配到共享报告的完整流程，测试模型使用固定输出。

2026 年 12 月 7 日本地复验通过 25 项 Node 测试和 22 项 Flutter 邀请及导航测试，合盘模块静态分析通过。虚构资料经本机账户与合盘 HTTP 服务生成两份测试报告，重新打开 SQLite 文件后可分别读回。同日使用当前工作区构建的 x86_64 调试 APK 和隔离测试服务，通过接口创建一条测试链接，验证 Android 模拟器从测试链接冷启动、游客授权并填写资料、提交进入生成状态、重新打开原链接回到记录以及在原记录重试。发起方登录后打开了同一邀请的 Android 系统分享面板，面板显示邀请文案和 HTTPS 链接。该轮在模型阶段注入失败以验证恢复流程。发起方从首页录入盘面并创建链接已由 Flutter 测试覆盖，模拟器全流程补验遇到设备掉线。

同日更新了现有公网测试服务器的合盘服务。测试服务器的邀请库使用部署侧 PostgreSQL 适配，部署包保留旧库的 PostgreSQL 接线，并在提交时锁定对应的分享行。切换前在独立 PostgreSQL 库通过 8 项邀请测试，并备份现有邀请库及旧版文件。切换后核对服务健康、去重索引、公网落地页和 Android 签名关联。配套的 `Jovian-Share-Preview-0.1.15.apk` 为单独交付的测试包。

用户反馈用新版测试包打开邀请链接，以游客身份填写资料并成功生成一次合盘结果。该反馈覆盖单接收方流程，未附模型请求日志。微信、QQ、抖音的实际收发，以及同一链接的多人真机提交与发起方回看，仍待验收。

2026 年 12 月 8 日，公网测试邀请页已改用 `Jovian-Share-Preview-0.1.16.apk` 的专用下载地址。已核对公网完整下载字节与签名包一致、App Links 签名关联正确。合盘服务已部署繁忙状态，Node 回归 26 项、Flutter 邀请及导航 22 项、隔离 PostgreSQL 邀请 9 项通过，合盘模块静态分析通过。已验证邀请页在新用户流程完成前拦截返回。微信和 QQ 内置浏览器、真机返回手势及多人收发仍需实测。

同日完成 iOS 本地代码接线。Windows 上的 25 项 Flutter 邀请及导航测试通过，覆盖 Android 和 iOS 平台变体的发送、游客提交及繁忙重试，以及 iOS 网页安装入口。合盘模块、启动装配和应用入口的 Dart 静态分析通过。iOS 原生编译、签名包、测试域关联和 iPhone 真机收发待验证。
