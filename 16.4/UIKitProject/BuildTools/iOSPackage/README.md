# iOS Dev 自动打包、蒲公英上传与飞书通知工具

这套工具使用 macOS/Xcode 自带能力完成以下流程：

```text
配置检查
  → 读取 Xcode Version / Build
  → 读取 Git 分支和最近提交
  → 飞书“开始打包”卡片
  → xcodebuild Archive
  → Debugging + Automatically manage signing 导出 IPA
  → 蒲公英 API 2.0 快速上传并等待发布
  → 飞书“打包成功”卡片和蒲公英安装按钮
```

完整打包和仅上传模式中，开启 `FEISHU_NOTIFY_ON_FAILURE` 且通知配置可用时，前置检查及后续流程失败都会尝试发送红色失败卡片。创建产物目录后产生的构建日志会保留；更早的检查错误输出到终端。`--check`、`--dry-run` 不发送通知。

## 1. 环境要求

只需要以下工具，不需要安装 Fastlane、Ruby Gem、jq 或 Python 第三方包：

- Xcode 和 Xcode Command Line Tools
- Python 3
- curl
- Git
- 项目自身依赖；当前项目使用 CocoaPods，因此需保证 `Pods/` 和 workspace 可用

检查命令：

```bash
xcodebuild -version
python3 --version
curl --version
git --version
```

## 2. Xcode 自动签名前置条件

当前默认导出行为对应 Xcode GUI：

```text
Archive
→ Distribute App
→ Custom
→ Debugging
→ Automatically manage signing
```

脚本生成的核心导出配置为：

```text
method = debugging
signingStyle = automatic
```

使用前请确认：

1. Xcode → Settings → Accounts 已登录 Apple Developer 账号。
2. 登录账号有配置文件中 `DEVELOPMENT_TEAM` 对应团队的权限。
3. Dev Target 的 Signing & Capabilities 已选择同一 Team，并启用 Automatically manage signing。
4. App Bundle ID 和所需 Capabilities 已在 Apple Developer 后台存在。
5. 需要安装 IPA 的设备已登记到开发团队；Debugging 包不能安装到未登记设备。

脚本在 Archive 和 Export 阶段都会传入 `-allowProvisioningUpdates`，允许 Xcode 自动获取或更新开发签名资源。

## 3. 配置文件

所有项目参数、服务地址和密钥均集中在：

```text
BuildTools/iOSPackage/config.local.sh
```

配置模板为：

```text
BuildTools/iOSPackage/config.example.sh
```

`config.local.sh` 已加入 `.gitignore`。通过 Factory 创建工程时，会按新项目名生成这份配置。手动复制模板时，可用以下命令创建配置：

```bash
cp BuildTools/iOSPackage/config.example.sh \
   BuildTools/iOSPackage/config.local.sh
chmod 600 BuildTools/iOSPackage/config.local.sh
```

当前工程的配置示例：

```text
Workspace: UIKitProject.xcworkspace
Scheme: UIKitProject_dev
Configuration: Release
Bundle ID: com.unbing.UIKitProject.dev
Export method: debugging
Signing style: automatic
```

使用 `UIKitProject_dis_internal` 打包时，将 Scheme 改为 `UIKitProject_dis_internal`，并将预期 Bundle ID 改为 `com.unbing.UIKitProject`。也可以复制一份配置并用 `--config` 选择。

完整上传与通知流程需要填写以下三项本地配置：

```bash
PGYER_API_KEY="蒲公英 API Key"
PGYER_INSTALL_PASSWORD="蒲公英安装密码"
FEISHU_WEBHOOK_URL="飞书机器人完整 Webhook URL"
```

如果飞书机器人开启了签名校验，还需要填写：

```bash
FEISHU_SIGN_SECRET="飞书签名密钥"
```

配置文件内每个项目均有简体中文说明，包括上传区域、超时、通知开关和 Git 提交条数。

## 4. 飞书机器人配置

1. 打开需要接收通知的飞书群。
2. 进入“群设置 → 群机器人 → 添加机器人 → 自定义机器人”。
3. 配置机器人名称和安全策略。
4. 复制完整 Webhook URL 到 `FEISHU_WEBHOOK_URL`。
5. 如果安全策略启用了签名校验，将签名密钥写入 `FEISHU_SIGN_SECRET`。

飞书自定义机器人说明：<https://open.feishu.cn/document/client-docs/bot-v3/add-custom-bot>

飞书卡片包含：

- 应用名称
- Git 分支
- Version
- Build
- 更新明细（可手动传入，未传时使用最近 Git 提交历史）
- 蒲公英安装按钮（上传成功后）
- 执行时间

单独测试飞书，不打包、不上传：

```bash
BuildTools/iOSPackage/build.sh --notify-test
```

该模式只要求 Python、应用名称和飞书配置，不检查 Xcode 或 Git。版本和分支显示为 `-`；发送失败返回非零退出码。

## 5. 蒲公英配置

在蒲公英后台的“API 信息”页面获取 API Key，填入 `PGYER_API_KEY`。

工具使用蒲公英 API 2.0 推荐的快速上传流程：

1. 请求 `getCOSToken` 获取临时上传地址。
2. 使用系统 curl 流式上传 IPA。
3. 每隔数秒调用 `buildInfo`，直到发布成功或超时。
4. 从响应的 `buildShortcutUrl` 动态生成安装地址。

COS 临时签名字段使用 `curl --form-string` 发送，与蒲公英官方 Shell 示例保持一致。上传失败时会解析并输出 COS 返回的 `Code`、`Message` 和 `RequestId`，但不会输出 API Key 或临时签名。

蒲公英官方接口说明：<https://www.pgyer.com/doc/view/api_upload>

安装方式配置：

```text
PGYER_INSTALL_TYPE=1  公开安装
PGYER_INSTALL_TYPE=2  密码安装
PGYER_INSTALL_TYPE=3  邀请安装
```

密码安装时必须填写 `PGYER_INSTALL_PASSWORD`。

## 6. 使用命令

首次运行建议按以下顺序执行。

### 6.1 安全预览

读取真实工程设置并打印关键命令，但不打包、不联网：

```bash
BuildTools/iOSPackage/build.sh --dry-run
```

### 6.2 检查完整配置

检查工程、Scheme、自动签名、Bundle ID 及服务密钥，但不发请求：

```bash
BuildTools/iOSPackage/build.sh --check
```

### 6.3 测试飞书

```bash
BuildTools/iOSPackage/build.sh --notify-test
```

### 6.4 只打包，不上传蒲公英

```bash
BuildTools/iOSPackage/build.sh --skip-upload
```

### 6.5 完整打包、上传和通知

```bash
BuildTools/iOSPackage/build.sh
```

手动指定本次更新明细：

```bash
BuildTools/iOSPackage/build.sh \
  --update-desc "修复相册扫描问题并优化首页加载速度"
```

多条更新可以在参数中使用 `\n`，脚本会自动转换为真实换行：

```bash
BuildTools/iOSPackage/build.sh \
  --update-desc '1. 更新 SDK\n2. 模拟 AF nofree 事件'
```

该内容会同时用于飞书卡片的“更新明细”和蒲公英更新说明。未传参数或内容为空时，默认读取 `GIT_COMMIT_COUNT` 指定条数的最近 Git 提交历史。

### 6.6 只上传已有 IPA

打包已经成功、只有蒲公英上传失败时，可以直接重试现有 IPA：

```bash
BuildTools/iOSPackage/build.sh \
  --upload-only /绝对路径/UIKitProject_dev.ipa \
  --update-desc "补充测试包"
```

该模式不检查 Xcode 工程或签名配置，也不会重新 Archive。项目目录和 Git 仍用于读取分支与默认更新说明；上传成功后使用蒲公英返回的版本号发送包含安装按钮的飞书卡片。

### 6.7 跳过 clean

```bash
BuildTools/iOSPackage/build.sh --skip-clean
```

### 6.8 使用其他配置文件

```bash
BuildTools/iOSPackage/build.sh --config /绝对路径/another-project.sh
```

## 7. 构建产物

每次执行会生成独立的时间戳目录：

```text
BuildTools/iOSPackage/output/年月日_时分秒/
├── UIKitProject_dev.xcarchive
├── ExportOptions.plist
├── build.log
└── export/
    └── UIKitProject_dev.ipa
```

这些内容位于 `BuildTools/iOSPackage/output/`，已被项目 `.gitignore` 排除，不会进入 Git。

## 8. 常见问题

### Xcode 提示没有账号或无法创建 Profile

确认 Xcode 已登录正确账号，并且账号属于配置的 Team。还要确认 Bundle ID 和项目 Capabilities 已在 Apple Developer 后台配置。

### IPA 无法安装到测试设备

默认 `debugging` 是开发调试分发，测试设备必须已登记并包含在开发描述文件中。面向更多设备分发时，应改用其他导出方式和对应签名资源。

### 自动签名失败但 Xcode GUI 可以导出

先在同一台机器使用 Xcode GUI 对 `UIKitProject_dev` 成功 Archive/Distribute 一次，确认账号协议、证书和设备授权均已处理，然后重新执行脚本。

### 飞书通知失败但打包成功

飞书通知失败不会覆盖打包结果。检查 Webhook 是否完整、安全关键词是否匹配；启用签名校验时还要检查 `FEISHU_SIGN_SECRET`。

### 从其他目录执行

脚本会根据自身位置和配置解析项目路径，可以从任意工作目录运行，不要求先 `cd` 到项目根目录。

## 9. 脚本回归检查

以下测试使用临时 Git 仓库和 worktree，并替换构建、上传及通知命令，不读取本地服务密钥或访问外部服务：

```bash
python3 -m unittest discover -s BuildTools/iOSPackage/tests -v
```
