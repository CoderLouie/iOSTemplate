#!/usr/bin/env bash

###############################################################################
# iOS Dev 自动打包工具配置模板
#
# 使用方法：
# 1. 复制本文件为 config.local.sh。
# 2. 按项目实际情况填写所有“需要填写”的配置。
# 3. config.local.sh 包含密钥，已经在项目 .gitignore 中忽略，请勿提交。
###############################################################################

# ============================== 项目配置 =====================================

# 项目根目录。相对路径以本配置文件所在目录为基准。
PROJECT_ROOT="../.."

# Xcode 构建容器类型，可选值：workspace、project。
# 使用 CocoaPods 的项目通常填写 workspace。
XCODE_CONTAINER_TYPE="workspace"

# Workspace 或 Project 路径。相对路径以 PROJECT_ROOT 为基准。
XCODE_CONTAINER_PATH="UIKitProject.xcworkspace"

# 用于打包的 Shared Scheme 名称。
XCODE_SCHEME="UIKitProject_dev"

# Archive 使用的构建配置。Dev Target 通常仍使用 Release 进行归档。
XCODE_CONFIGURATION="Release"

# Xcode 开发团队 Team ID，用于自动签名和导出。
DEVELOPMENT_TEAM="3VZYV6W78T"

# 预期的主 App Bundle ID，用于在打包前校验是否选错 Target；留空则不校验。
EXPECTED_BUNDLE_IDENTIFIER="com.unbing.UIKitProject.dev"

# 飞书卡片中显示的应用名称。
APP_DISPLAY_NAME="UIKitProject Dev"

# Xcode 导出方式。
# debugging 对应 GUI：Distribute App → Custom → Debugging。
EXPORT_METHOD="debugging"

# 导出签名方式。automatic 对应 GUI：Automatically manage signing。
EXPORT_SIGNING_STYLE="automatic"

# 是否允许 Xcode 连接 Apple Developer 服务并自动获取签名资源。
ALLOW_PROVISIONING_UPDATES="true"

# Archive 前是否执行 clean，可选值：true、false。
CLEAN_BEFORE_ARCHIVE="true"

# 构建产物根目录。相对路径以 PROJECT_ROOT 为基准，默认放在工具目录下。
OUTPUT_DIRECTORY="BuildTools/iOSPackage/output"

# 指定 Xcode Developer 目录；留空时使用 xcode-select 当前选择的 Xcode。
DEVELOPER_DIR_PATH=""

# xcodebuild 命令；一般无需修改。
XCODEBUILD_COMMAND="xcodebuild"

# Python 3 命令；macOS/Xcode 环境通常可直接使用 python3。
PYTHON3_COMMAND="python3"

# curl 命令；macOS 系统自带，一般无需修改。
CURL_COMMAND="curl"

# ============================== 蒲公英配置 ===================================

# 蒲公英 API Key，在蒲公英“API 信息”页面获取。
PGYER_API_KEY="请填写蒲公英 API Key"

# 安装方式：1=公开安装，2=密码安装，3=邀请安装。
PGYER_INSTALL_TYPE="2"

# 安装密码；PGYER_INSTALL_TYPE=2 时必填，其余方式可留空。
PGYER_INSTALL_PASSWORD="请填写安装密码"

# 上传区域：1=海外加速，2=中国大陆加速，留空则由蒲公英自动判断。
PGYER_OVERSEA=""

# 指定更新的蒲公英渠道短链；不使用渠道时留空。
PGYER_CHANNEL_SHORTCUT=""

# 蒲公英获取上传凭证接口。
PGYER_GET_TOKEN_URL="https://api.pgyer.com/apiv2/app/getCOSToken"

# 蒲公英查询发布结果接口。
PGYER_BUILD_INFO_URL="https://api.pgyer.com/apiv2/app/buildInfo"

# 蒲公英安装页根地址，最终会自动拼接接口返回的短链。
PGYER_INSTALL_BASE_URL="https://www.pgyer.com"

# 查询蒲公英发布状态的间隔秒数，官方建议 3～5 秒。
PGYER_POLL_INTERVAL_SECONDS="5"

# 等待蒲公英发布完成的最大秒数。
PGYER_PUBLISH_TIMEOUT_SECONDS="180"

# 单次蒲公英 API 请求的超时秒数。
PGYER_REQUEST_TIMEOUT_SECONDS="30"

# IPA 文件上传的最大秒数；大文件或较慢网络建议保留 1800 秒。
PGYER_UPLOAD_TIMEOUT_SECONDS="1800"

# 临时网络错误或服务端 5xx 的最大上传尝试次数；403 不会自动重试。
PGYER_UPLOAD_MAX_RETRIES="3"

# ============================== 飞书配置 =====================================

# 飞书群自定义机器人的完整 Webhook URL。
FEISHU_WEBHOOK_URL="请填写飞书 Webhook URL"

# 飞书机器人签名密钥；未开启“签名校验”时留空。
FEISHU_SIGN_SECRET=""

# 单次飞书 Webhook 请求的超时秒数。
FEISHU_REQUEST_TIMEOUT_SECONDS="15"

# 是否在开始打包时发送飞书消息，可选值：true、false。
FEISHU_NOTIFY_ON_START="true"

# 是否在打包失败时发送飞书消息，可选值：true、false。
FEISHU_NOTIFY_ON_FAILURE="true"

# ============================== Git 信息配置 ================================

# 未传 --update-desc 时，默认更新明细包含的最近提交条数。
GIT_COMMIT_COUNT="5"
