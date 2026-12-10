# 账户设置

> **注释是底线。** 文档、注释、代码必须对齐。没有文档依据的代码不得直接编写，须先补齐或更新文档。没有注释的代码不得提交。

## 帮助、反馈和隐私清单

「设置 → 帮助与反馈」提供登录找回、报告归档、AI 授权及消息举报的常见问题。会员和游客都可提交问题、建议或 AI 内容投诉。反馈仅发送用户填写的分类与描述，及用于核对当前会话的身份标识。业务记录、附件和诊断日志不会自动附带。表单最多 600 字，服务端保存成功才显示回执，失败时保留输入供重试。

Node 账户服务通过 `POST /account/feedback` 接收 `{kind, detail, expectedScope}`，类别为 `problem`、`suggestion` 或 `ai_content`。接口要求当前会员或游客会话已确认必要协议，校验客户端预期身份并按身份及来源限流。提交返回 `201` 和 `{id}`。反馈保存在账户 SQLite 的 `account_support_feedback` 表，会员反馈与账户关联并随注销删除，游客反馈不保存游客 ID。账户服务启动和每小时维护时清理超过 90 天的反馈。运营人员在服务器上使用有数据库读取权限的账号运行 `node src/features/account/server/feedback-inbox.mjs`，按提交时间查看最近 50 条。请在账户服务所在目录使用同一个 `APP_ACCOUNT_DB` 配置。该命令只读，反馈没有公开列表接口。

设置页底部提供「个人信息收集清单」和「第三方信息共享清单」。两页可在设备内直接阅读，采用适合窄屏的分组条目。收集清单按功能列出信息类别、用途、触发方式和处理位置。共享清单按接收方列出用途、字段、共享方式、触发条件和可复制的官方政策链接。区分服务端 API、依部署启用的渠道和用户主动通过系统选择的分享应用。正式发布前，按部署核验实际接收方、邮件适配器、处理地区及留存安排，再更新页面。入口为随包说明，协议确认流程继续使用账户服务发布的版本。

格式调研参考 [DeepSeek 个人信息收集清单](https://cdn.deepseek.com/policies/zh-CN/collected-personal-information.html)、[哔哩哔哩第三方信息共享清单](https://www.bilibili.com/blackboard/activity-JDBsks4XG.html) 和 [Apple 网站反馈](https://www.apple.com.cn/contact/feedback/)。字段和操作以木星环当前代码为准。

## Android 版本更新

`GET /app-updates/android/latest` 供 Android 客户端检查版本，响应不会包含账户资料。账户服务在仓库根目录的 `.env` 读取两个配置。

- `APP_ANDROID_RELEASE_FILE` 指向发布清单，可使用 `.local/android-release.json`。
- `ANDROID_UPDATE_DOWNLOAD_ORIGIN` 是允许的 HTTPS 下载来源。Flutter Android 构建参数使用同一个来源。

清单格式如下。发布时使用正式包名、递增版本号、更新说明和签名包下载地址。

```json
{
  "release": {
    "applicationId": "com.jovian.preview",
    "versionCode": 12,
    "versionName": "1.2.0",
    "notes": ["本次更新内容"],
    "downloadUrl": "https://downloads.example.com/jovian.apk"
  }
}
```

服务每次检查都会读取清单。配置尚未启用或清单内容为 `{"release":null}` 时返回暂无发布。已配置但无法读取或校验时返回 503。替换清单前先准备好对应的下载文件。
