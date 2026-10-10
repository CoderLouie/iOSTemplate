#!/usr/bin/env bash

###############################################################################
# SweepGo Dev 自动打包本地配置
#
# 本文件集中保存当前项目的全部打包配置和服务密钥。
# 文件已经被 .gitignore 忽略，填写真实密钥后不要提交或发送给他人。
###############################################################################

# ============================== 项目配置 =====================================

# 项目根目录。相对路径以本配置文件所在目录为基准。
PROJECT_ROOT="../.."

# 当前项目使用 CocoaPods，因此从 workspace 构建。
XCODE_CONTAINER_TYPE="workspace"

# SweepGo 的 CocoaPods Workspace 路径。
XCODE_CONTAINER_PATH="UIKitProject.xcworkspace"

# Dev Target 对应的 Shared Scheme。
XCODE_SCHEME="UIKitProject_dev"

# GUI 中 Archive 使用 Release 配置。
XCODE_CONFIGURATION="Release"

# SweepGo_dev 当前配置的 Apple Developer Team ID。
DEVELOPMENT_TEAM="3VZYV6W78T"

# SweepGo_dev 的 Bundle ID，用于防止误打其他 Target。
# EXPECTED_BUNDLE_IDENTIFIER="com.go.clean.easily"

# 飞书卡片中显示的应用名称。
APP_DISPLAY_NAME="UIKitProject_Dev"

# 对应 Xcode GUI：Distribute App → Custom → Debugging。
EXPORT_METHOD="debugging"

# 对应 Xcode GUI：Automatically manage signing。
EXPORT_SIGNING_STYLE="automatic"

# 允许 Xcode 自动获取或更新开发证书与描述文件。
ALLOW_PROVISIONING_UPDATES="true"

# 每次归档前执行 clean，降低旧缓存影响。
CLEAN_BEFORE_ARCHIVE="true"

# 构建产物输出到工具目录下的 output 目录，并由 .gitignore 忽略。
OUTPUT_DIRECTORY="BuildTools/iOSPackage/output"

# 留空表示使用 xcode-select 当前选择的 Xcode。
DEVELOPER_DIR_PATH=""

# 系统构建命令，一般无需修改。
XCODEBUILD_COMMAND="xcodebuild"

# 系统 Python 3 命令，一般无需修改。
PYTHON3_COMMAND="python3"

# 系统 curl 命令，一般无需修改。
CURL_COMMAND="curl"

# ============================== 蒲公英配置 ===================================

# 需要填写：蒲公英“API 信息”页面中的 API Key。
PGYER_API_KEY="2854841da9b34bc369b95ec171afd5af"

# 2 表示测试包使用密码安装。 1 为公开、2 为密码、3 为邀请
PGYER_INSTALL_TYPE="1"

# 需要填写：蒲公英安装密码。
PGYER_INSTALL_PASSWORD=""

# 留空表示由蒲公英根据当前网络自动选择上传区域。
PGYER_OVERSEA=""

# 不指定渠道短链；如需固定更新某个渠道，可填写渠道短链标识。
PGYER_CHANNEL_SHORTCUT=""

# 蒲公英 API 2.0 获取上传凭证接口。
PGYER_GET_TOKEN_URL="https://api.pgyer.com/apiv2/app/getCOSToken"

# 蒲公英 API 2.0 查询发布结果接口。
PGYER_BUILD_INFO_URL="https://api.pgyer.com/apiv2/app/buildInfo"

# 蒲公英安装页面根地址。
PGYER_INSTALL_BASE_URL="https://www.pgyer.com"

# 每 5 秒查询一次发布状态。
PGYER_POLL_INTERVAL_SECONDS="5"

# 最多等待 180 秒完成发布。
PGYER_PUBLISH_TIMEOUT_SECONDS="180"

# 单次网络请求最多等待 30 秒。
PGYER_REQUEST_TIMEOUT_SECONDS="30"

# IPA 文件最多允许上传 1800 秒，和蒲公英官方示例保持一致。
PGYER_UPLOAD_TIMEOUT_SECONDS="1800"

# 临时网络错误或服务端 5xx 最多尝试 3 次，403 不自动重试。
PGYER_UPLOAD_MAX_RETRIES="3"

# ============================== 飞书配置 =====================================

# 需要填写：飞书群自定义机器人的完整 Webhook URL。
FEISHU_WEBHOOK_URL="https://open.feishu.cn/open-apis/bot/v2/hook/ba10d73e-30f4-4233-96db-47b0288ee72d"

# 可选：机器人启用签名校验时填写签名密钥，否则留空。
FEISHU_SIGN_SECRET=""

# 单次飞书请求最多等待 15 秒。
FEISHU_REQUEST_TIMEOUT_SECONDS="15"

# 开始打包时发送飞书通知。
FEISHU_NOTIFY_ON_START="false"

# 打包失败时发送飞书通知。
FEISHU_NOTIFY_ON_FAILURE="true"

# ============================== Git 信息配置 ================================

# 未传 --update-desc 时，消息和蒲公英更新说明展示最近 5 条提交。
GIT_COMMIT_COUNT="5"
