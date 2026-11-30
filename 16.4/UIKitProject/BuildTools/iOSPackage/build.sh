#!/usr/bin/env bash
set -Eeuo pipefail

###############################################################################
# iOS Dev 自动打包入口
#
# 流程：检查配置 → 读取版本与 Git 信息 → Archive → Debugging 自动签名导出
#      → 蒲公英 API 2.0 上传 → 飞书互动卡片通知。
###############################################################################

# 工具目录仅用于定位默认配置和同目录辅助脚本。
TOOL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$TOOL_DIR/config.local.sh"

# 命令行运行模式，默认执行完整打包上传流程。
MODE="build"
DRY_RUN="false"
SKIP_UPLOAD="false"
SKIP_CLEAN_OVERRIDE="false"
UPLOAD_ONLY_IPA=""
UPDATE_DESCRIPTION=""

# 运行上下文会在读取工程后填充，供日志和失败通知使用。
CURRENT_STEP="初始化"
APP_VERSION="-"
APP_BUILD="-"
GIT_BRANCH="-"
GIT_COMMITS="-"
LOG_FILE="-"
INSTALL_URL=""

# 打印命令使用说明。
usage() {
  cat <<'USAGE'
用法：
  BuildTools/iOSPackage/build.sh [选项]

选项：
  --config <path>   使用指定配置文件，便于多个项目复用同一套工具
  --check           只检查本机、工程和服务配置，不执行网络请求或打包
  --notify-test     只发送一条飞书测试消息
  --upload-only <ipa>
                     只上传已有 IPA 到蒲公英并发送结果通知
  --update-desc <text>
                     指定本次更新说明；未传时使用最近 Git 提交历史
  --dry-run         检查工程并打印关键打包参数，不打包、不上传、不通知
  --skip-upload     只 Archive 和导出 IPA，不上传蒲公英
  --skip-clean      Archive 前跳过 clean
  -h, --help        显示帮助

首次使用：
  1. 编辑 BuildTools/iOSPackage/config.local.sh
  2. 填写 PGYER_API_KEY、PGYER_INSTALL_PASSWORD、FEISHU_WEBHOOK_URL
  3. 执行 BuildTools/iOSPackage/build.sh --check
  4. 执行 BuildTools/iOSPackage/build.sh
USAGE
}

# 输出普通流程日志。
log() {
  printf '[%s] %s\n' "$(date '+%H:%M:%S')" "$*"
}

# 输出警告但不中断主流程。
warn() {
  printf '[%s] 警告：%s\n' "$(date '+%H:%M:%S')" "$*" >&2
}

# 输出错误并终止流程。
fail() {
  printf '[%s] 错误：%s\n' "$(date '+%H:%M:%S')" "$*" >&2
  return 1
}

# 将命令以可复制的安全格式打印出来。
print_command() {
  printf '  '
  printf '%q ' "$@"
  printf '\n'
}

# 解析命令行参数，避免使用者修改脚本即可切换常用模式。
parse_args() {
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --config)
        [[ $# -ge 2 ]] || fail "--config 后需要配置文件路径"
        CONFIG_FILE="$2"
        shift 2
        ;;
      --check)
        MODE="check"
        shift
        ;;
      --notify-test)
        MODE="notify-test"
        shift
        ;;
      --upload-only)
        [[ $# -ge 2 ]] || fail "--upload-only 后需要 IPA 文件路径"
        MODE="upload-only"
        UPLOAD_ONLY_IPA="$2"
        shift 2
        ;;
      --update-desc)
        [[ $# -ge 2 ]] || fail "--update-desc 后需要更新说明"
        # 单引号中的 \n 不会被 Shell 展开，这里主动转换为真实换行，方便命令行输入多行说明。
        UPDATE_DESCRIPTION="${2//\\n/$'\n'}"
        shift 2
        ;;
      --dry-run)
        DRY_RUN="true"
        shift
        ;;
      --skip-upload)
        SKIP_UPLOAD="true"
        shift
        ;;
      --skip-clean)
        SKIP_CLEAN_OVERRIDE="true"
        shift
        ;;
      -h|--help)
        usage
        exit 0
        ;;
      *)
        fail "未知参数：$1"
        ;;
    esac
  done
}

# 判断配置值是否为 true。
is_true() {
  [[ "${1:-}" == "true" ]]
}

# 检查配置变量是否已经填写，空值和模板占位文字都视为未填写。
require_config() {
  local name="$1"
  local value="${!name:-}"
  [[ -n "$value" ]] || fail "配置项 $name 不能为空，请检查 $CONFIG_FILE"
  [[ "$value" != 请填写* ]] || fail "配置项 $name 仍是模板占位值，请检查 $CONFIG_FILE"
}

# 读取单一配置文件，具体配置由各运行模式按需校验。
load_config() {
  if [[ "$CONFIG_FILE" != /* ]]; then
    CONFIG_FILE="$(pwd)/$CONFIG_FILE"
  fi
  [[ -f "$CONFIG_FILE" ]] || fail "找不到配置文件：$CONFIG_FILE"
  CONFIG_FILE="$(cd "$(dirname "$CONFIG_FILE")" && pwd)/$(basename "$CONFIG_FILE")"

  # shellcheck disable=SC1090
  source "$CONFIG_FILE"
}

# 解析构建和上传所需的项目、产物目录，不依赖 Xcode 配置。
prepare_project_paths() {
  require_config PROJECT_ROOT
  require_config OUTPUT_DIRECTORY
  local config_dir
  config_dir="$(dirname "$CONFIG_FILE")"
  if [[ "$PROJECT_ROOT" != /* ]]; then
    PROJECT_ROOT="$config_dir/$PROJECT_ROOT"
  fi
  PROJECT_ROOT="$(cd "$PROJECT_ROOT" && pwd)"

  if [[ "$OUTPUT_DIRECTORY" != /* ]]; then
    OUTPUT_DIRECTORY="$PROJECT_ROOT/$OUTPUT_DIRECTORY"
  fi
}

# 使用 Git 自身识别普通仓库和 worktree，供默认更新说明使用。
check_git_repository() {
  require_config GIT_COMMIT_COUNT
  command -v git >/dev/null 2>&1 || fail "找不到 git"
  [[ "$(git -C "$PROJECT_ROOT" rev-parse --is-inside-work-tree 2>/dev/null)" == "true" ]] \
    || fail "PROJECT_ROOT 不是 Git 工作区：$PROJECT_ROOT"
}

# 检查完整流程需要的蒲公英与飞书配置。
check_service_config() {
  require_config PGYER_API_KEY
  require_config PGYER_INSTALL_TYPE
  require_config PGYER_GET_TOKEN_URL
  require_config PGYER_BUILD_INFO_URL
  require_config PGYER_INSTALL_BASE_URL
  require_config PGYER_POLL_INTERVAL_SECONDS
  require_config PGYER_PUBLISH_TIMEOUT_SECONDS
  require_config PGYER_REQUEST_TIMEOUT_SECONDS
  require_config PGYER_UPLOAD_TIMEOUT_SECONDS
  require_config PGYER_UPLOAD_MAX_RETRIES
  require_config FEISHU_WEBHOOK_URL
  require_config FEISHU_REQUEST_TIMEOUT_SECONDS

  [[ "$PGYER_INSTALL_TYPE" =~ ^[123]$ ]] \
    || fail "PGYER_INSTALL_TYPE 只能填写 1、2 或 3"
  if [[ "$PGYER_INSTALL_TYPE" == "2" ]]; then
    require_config PGYER_INSTALL_PASSWORD
  fi
  [[ "$FEISHU_WEBHOOK_URL" == http://* || "$FEISHU_WEBHOOK_URL" == https://* ]] \
    || fail "FEISHU_WEBHOOK_URL 必须是完整的 HTTP/HTTPS 地址"
}

# 校验构建模式所需的 Xcode 配置、命令和构建容器。
check_tools_and_project() {
  require_config XCODE_CONTAINER_TYPE
  require_config XCODE_CONTAINER_PATH
  require_config XCODE_SCHEME
  require_config XCODE_CONFIGURATION
  require_config DEVELOPMENT_TEAM
  require_config EXPORT_METHOD
  require_config EXPORT_SIGNING_STYLE
  require_config ALLOW_PROVISIONING_UPDATES
  require_config CLEAN_BEFORE_ARCHIVE
  require_config XCODEBUILD_COMMAND
  require_config CURL_COMMAND
  if [[ "$XCODE_CONTAINER_PATH" != /* ]]; then
    XCODE_CONTAINER_PATH="$PROJECT_ROOT/$XCODE_CONTAINER_PATH"
  fi
  if [[ -n "${DEVELOPER_DIR_PATH:-}" ]]; then
    export DEVELOPER_DIR="$DEVELOPER_DIR_PATH"
  fi
  command -v "$XCODEBUILD_COMMAND" >/dev/null 2>&1 || fail "找不到 $XCODEBUILD_COMMAND"
  command -v "$CURL_COMMAND" >/dev/null 2>&1 || fail "找不到 $CURL_COMMAND"
  [[ -e "$XCODE_CONTAINER_PATH" ]] || fail "找不到 Xcode 构建容器：$XCODE_CONTAINER_PATH"
  [[ "$XCODE_CONTAINER_TYPE" == "workspace" || "$XCODE_CONTAINER_TYPE" == "project" ]] \
    || fail "XCODE_CONTAINER_TYPE 只能是 workspace 或 project"
  [[ "$EXPORT_SIGNING_STYLE" == "automatic" ]] \
    || fail "当前工具仅实现 Automatically manage signing，请设置 EXPORT_SIGNING_STYLE=automatic"
}

# 根据 workspace/project 配置生成 xcodebuild 共用参数。
prepare_container_args() {
  if [[ "$XCODE_CONTAINER_TYPE" == "workspace" ]]; then
    CONTAINER_ARGS=(-workspace "$XCODE_CONTAINER_PATH")
  else
    CONTAINER_ARGS=(-project "$XCODE_CONTAINER_PATH")
  fi
}

# 从 xcodebuild -showBuildSettings 输出中读取指定设置的首个值。
read_build_setting() {
  local settings="$1"
  local key="$2"
  printf '%s\n' "$settings" \
    | awk -F ' = ' -v target_key="$key" '
        {
          name=$1
          gsub(/^[[:space:]]+|[[:space:]]+$/, "", name)
          # 仅输出首个值，但读完整个输入，避免上游 printf 收到 SIGPIPE。
          if (!found && name == target_key) { print $2; found=1 }
        }
      '
}

# 读取并校验 Scheme 对应的 Version、Build、Bundle ID 和自动签名状态。
load_build_metadata() {
  CURRENT_STEP="读取 Xcode 构建配置"
  local settings bundle_id code_sign_style resolved_team
  settings="$(
    "$XCODEBUILD_COMMAND" \
      "${CONTAINER_ARGS[@]}" \
      -scheme "$XCODE_SCHEME" \
      -configuration "$XCODE_CONFIGURATION" \
      -destination "generic/platform=iOS" \
      -showBuildSettings
  )"

  APP_VERSION="$(read_build_setting "$settings" MARKETING_VERSION)"
  APP_BUILD="$(read_build_setting "$settings" CURRENT_PROJECT_VERSION)"
  bundle_id="$(read_build_setting "$settings" PRODUCT_BUNDLE_IDENTIFIER)"
  code_sign_style="$(read_build_setting "$settings" CODE_SIGN_STYLE)"
  resolved_team="$(read_build_setting "$settings" DEVELOPMENT_TEAM)"

  [[ -n "$APP_VERSION" ]] || fail "无法读取 MARKETING_VERSION"
  [[ -n "$APP_BUILD" ]] || fail "无法读取 CURRENT_PROJECT_VERSION"
  [[ "$code_sign_style" == "Automatic" ]] \
    || fail "Scheme $XCODE_SCHEME 当前不是 Automatic Signing，而是：${code_sign_style:-未知}"
  [[ "$resolved_team" == "$DEVELOPMENT_TEAM" ]] \
    || fail "工程 Team ID（$resolved_team）与配置（$DEVELOPMENT_TEAM）不一致"
  if [[ -n "${EXPECTED_BUNDLE_IDENTIFIER:-}" && "$bundle_id" != "$EXPECTED_BUNDLE_IDENTIFIER" ]]; then
    fail "工程 Bundle ID（$bundle_id）与配置（$EXPECTED_BUNDLE_IDENTIFIER）不一致"
  fi
}

# 读取当前分支和最近提交；未指定更新说明时，以提交历史作为默认内容。
load_git_metadata() {
  CURRENT_STEP="读取 Git 信息"
  GIT_BRANCH="$(git -C "$PROJECT_ROOT" branch --show-current)"
  if [[ -z "$GIT_BRANCH" ]]; then
    GIT_BRANCH="$(git -C "$PROJECT_ROOT" rev-parse --short HEAD)"
  fi
  GIT_COMMITS="$(
    git -C "$PROJECT_ROOT" log \
      -"$GIT_COMMIT_COUNT" \
      --pretty=format:'%h %s'
  )"
  [[ -n "$GIT_COMMITS" ]] || GIT_COMMITS="-"
  if [[ -z "$UPDATE_DESCRIPTION" ]]; then
    UPDATE_DESCRIPTION="$GIT_COMMITS"
  fi
}

# 打印本次打包所使用的非敏感配置摘要。
print_summary() {
  log "=== iOS Dev 自动打包配置 ==="
  log "项目：$PROJECT_ROOT"
  log "容器：$XCODE_CONTAINER_PATH"
  log "Scheme：$XCODE_SCHEME"
  log "Configuration：$XCODE_CONFIGURATION"
  log "应用：$APP_DISPLAY_NAME"
  log "Version：$APP_VERSION"
  log "Build：$APP_BUILD"
  log "分支：$GIT_BRANCH"
  log "导出方式：$EXPORT_METHOD"
  log "签名方式：$EXPORT_SIGNING_STYLE"
  log "Team ID：$DEVELOPMENT_TEAM"
}

# 调用 Python 辅助脚本发送飞书消息，由调用入口决定失败是否影响结果。
send_feishu_notification() {
  local status="$1"
  local install_url="${2:-}"
  local error_message="${3:-}"

  if [[ -z "${FEISHU_WEBHOOK_URL:-}" ]]; then
    warn "未配置 FEISHU_WEBHOOK_URL，跳过飞书通知"
    return 0
  fi

  env \
    FEISHU_WEBHOOK_URL="$FEISHU_WEBHOOK_URL" \
    FEISHU_SIGN_SECRET="${FEISHU_SIGN_SECRET:-}" \
    FEISHU_REQUEST_TIMEOUT_SECONDS="${FEISHU_REQUEST_TIMEOUT_SECONDS:-15}" \
    "${PYTHON3_COMMAND:-python3}" "$TOOL_DIR/feishu_notify.py" \
      --status "$status" \
      --app "${APP_DISPLAY_NAME:-iOS App}" \
      --branch "$GIT_BRANCH" \
      --version "$APP_VERSION" \
      --build "$APP_BUILD" \
      --update-desc "$UPDATE_DESCRIPTION" \
      --install-url "$install_url" \
      --error-message "$error_message"
}

# 捕获未处理错误，并在配置允许时发送失败卡片。
on_error() {
  local exit_code=$?
  trap - ERR
  # 命令替换中的错误交给主 Shell 通知，避免同一故障发送多条卡片。
  if (( BASH_SUBSHELL > 0 )); then
    exit "$exit_code"
  fi
  local reason="步骤：$CURRENT_STEP"
  if [[ "$LOG_FILE" != "-" ]]; then
    reason="${reason}"$'\n'"构建日志：$LOG_FILE"
  fi
  if ! is_true "$DRY_RUN" && [[ "$MODE" == "build" || "$MODE" == "upload-only" ]] \
    && is_true "${FEISHU_NOTIFY_ON_FAILURE:-false}"; then
    send_feishu_notification "failure" "" "$reason" || warn "飞书失败通知发送失败"
  fi
  printf '\n打包失败：%s（退出码 %s）\n' "$CURRENT_STEP" "$exit_code" >&2
  exit "$exit_code"
}

# 使用 Python 标准库生成 Xcode ExportOptions.plist，避免依赖额外模板工具。
write_export_options() {
  local plist_path="$1"
  "$PYTHON3_COMMAND" - "$plist_path" "$EXPORT_METHOD" "$EXPORT_SIGNING_STYLE" "$DEVELOPMENT_TEAM" <<'PY'
import plistlib
import sys

# 从 shell 参数构造与 Xcode GUI 选择一致的导出配置。
path, method, signing_style, team_id = sys.argv[1:]
options = {
    "destination": "export",
    "method": method,
    "signingStyle": signing_style,
    "stripSwiftSymbols": True,
    "teamID": team_id,
}
with open(path, "wb") as output:
    plistlib.dump(options, output, sort_keys=False)
PY
}

# 执行 xcodebuild archive，并把完整输出同步保存到日志。
archive_app() {
  CURRENT_STEP="Archive 应用"
  local archive_path="$1"
  local -a command=(
    "$XCODEBUILD_COMMAND"
    "${CONTAINER_ARGS[@]}"
    -scheme "$XCODE_SCHEME"
    -configuration "$XCODE_CONFIGURATION"
    -destination "generic/platform=iOS"
    -archivePath "$archive_path"
  )
  if is_true "$ALLOW_PROVISIONING_UPDATES"; then
    command+=(-allowProvisioningUpdates)
  fi
  if is_true "$CLEAN_BEFORE_ARCHIVE" && ! is_true "$SKIP_CLEAN_OVERRIDE"; then
    command+=(clean)
  fi
  command+=(archive)

  log "开始 Archive"
  "${command[@]}" 2>&1 | tee -a "$LOG_FILE"
}

# 按 Debugging + Automatically manage signing 导出 IPA。
export_ipa() {
  CURRENT_STEP="导出 Debugging IPA"
  local archive_path="$1"
  local export_path="$2"
  local export_options_plist="$3"
  local -a command=(
    "$XCODEBUILD_COMMAND"
    -exportArchive
    -archivePath "$archive_path"
    -exportPath "$export_path"
    -exportOptionsPlist "$export_options_plist"
  )
  if is_true "$ALLOW_PROVISIONING_UPDATES"; then
    command+=(-allowProvisioningUpdates)
  fi

  log "开始导出 IPA"
  "${command[@]}" 2>&1 | tee -a "$LOG_FILE"
}

# 上传 IPA 到蒲公英并从 JSON 结果中提取安装地址。
upload_to_pgyer() {
  CURRENT_STEP="上传并发布到蒲公英"
  local ipa_path="$1"
  local result_file="$2"
  local metadata_key metadata_value
  env \
    PGYER_API_KEY="$PGYER_API_KEY" \
    PGYER_INSTALL_TYPE="$PGYER_INSTALL_TYPE" \
    PGYER_INSTALL_PASSWORD="${PGYER_INSTALL_PASSWORD:-}" \
    PGYER_OVERSEA="${PGYER_OVERSEA:-}" \
    PGYER_CHANNEL_SHORTCUT="${PGYER_CHANNEL_SHORTCUT:-}" \
    PGYER_GET_TOKEN_URL="$PGYER_GET_TOKEN_URL" \
    PGYER_BUILD_INFO_URL="$PGYER_BUILD_INFO_URL" \
    PGYER_INSTALL_BASE_URL="$PGYER_INSTALL_BASE_URL" \
    PGYER_POLL_INTERVAL_SECONDS="$PGYER_POLL_INTERVAL_SECONDS" \
    PGYER_PUBLISH_TIMEOUT_SECONDS="$PGYER_PUBLISH_TIMEOUT_SECONDS" \
    PGYER_REQUEST_TIMEOUT_SECONDS="$PGYER_REQUEST_TIMEOUT_SECONDS" \
    PGYER_UPLOAD_TIMEOUT_SECONDS="$PGYER_UPLOAD_TIMEOUT_SECONDS" \
    PGYER_UPLOAD_MAX_RETRIES="$PGYER_UPLOAD_MAX_RETRIES" \
    CURL_COMMAND="$CURL_COMMAND" \
    "$PYTHON3_COMMAND" "$TOOL_DIR/pgyer_upload.py" \
      --ipa "$ipa_path" \
      --description "$UPDATE_DESCRIPTION" \
      > "$result_file" \
      2> >(tee -a "$LOG_FILE" >&2)
  while IFS=$'\t' read -r metadata_key metadata_value; do
    case "$metadata_key" in
      install_url) INSTALL_URL="$metadata_value" ;;
      build_version) [[ -n "$metadata_value" ]] && APP_VERSION="$metadata_value" ;;
      build_number) [[ -n "$metadata_value" ]] && APP_BUILD="$metadata_value" ;;
    esac
  done < <(
    "$PYTHON3_COMMAND" -c '
import json, sys
with open(sys.argv[1], encoding="utf-8") as source:
    result = json.load(source)
for key in ("install_url", "build_version", "build_number"):
    print(key + "\t" + str(result.get(key) or ""))
' "$result_file"
  )
  [[ -n "$INSTALL_URL" ]] || fail "蒲公英返回结果中缺少安装地址"
}

# 打印 dry-run 将使用的核心 xcodebuild 命令，不产生任何构建文件。
print_dry_run() {
  local preview_dir="$OUTPUT_DIRECTORY/<timestamp>"
  local -a archive_command=(
    "$XCODEBUILD_COMMAND" "${CONTAINER_ARGS[@]}"
    -scheme "$XCODE_SCHEME"
    -configuration "$XCODE_CONFIGURATION"
    -destination "generic/platform=iOS"
    -archivePath "$preview_dir/$XCODE_SCHEME.xcarchive"
  )
  if is_true "$ALLOW_PROVISIONING_UPDATES"; then
    archive_command+=(-allowProvisioningUpdates)
  fi
  if is_true "$CLEAN_BEFORE_ARCHIVE" && ! is_true "$SKIP_CLEAN_OVERRIDE"; then
    archive_command+=(clean)
  fi
  archive_command+=(archive)

  log "DRY RUN：将执行以下 Archive 命令"
  print_command "${archive_command[@]}"
  log "DRY RUN：导出参数 method=$EXPORT_METHOD, signingStyle=$EXPORT_SIGNING_STYLE"
}

# 协调整个检查、打包、上传和通知流程。
main() {
  parse_args "$@"
  trap on_error ERR
  CURRENT_STEP="读取配置"
  load_config
  require_config APP_DISPLAY_NAME
  require_config PYTHON3_COMMAND
  command -v "$PYTHON3_COMMAND" >/dev/null 2>&1 || fail "找不到 $PYTHON3_COMMAND"

  if [[ "$MODE" == "notify-test" ]] && ! is_true "$DRY_RUN"; then
    CURRENT_STEP="发送测试通知"
    require_config FEISHU_WEBHOOK_URL
    require_config FEISHU_REQUEST_TIMEOUT_SECONDS
    send_feishu_notification "start"
    exit 0
  fi

  CURRENT_STEP="检查项目目录和 Git"
  prepare_project_paths
  check_git_repository
  load_git_metadata

  if [[ "$MODE" == "upload-only" ]] && ! is_true "$DRY_RUN"; then
    CURRENT_STEP="检查上传配置和 IPA"
    require_config CURL_COMMAND
    command -v "$CURL_COMMAND" >/dev/null 2>&1 || fail "找不到 $CURL_COMMAND"
    check_service_config
    if [[ "$UPLOAD_ONLY_IPA" != /* ]]; then
      UPLOAD_ONLY_IPA="$(pwd)/$UPLOAD_ONLY_IPA"
    fi
    [[ -f "$UPLOAD_ONLY_IPA" ]] || fail "找不到需要上传的 IPA：$UPLOAD_ONLY_IPA"

    local upload_run_id upload_run_dir upload_result_file
    upload_run_id="$(date '+%Y%m%d_%H%M%S')"
    upload_run_dir="$OUTPUT_DIRECTORY/upload_only_$upload_run_id"
    upload_result_file="$upload_run_dir/pgyer-result.json"
    LOG_FILE="$upload_run_dir/upload.log"
    mkdir -p "$upload_run_dir"
    : > "$LOG_FILE"

    upload_to_pgyer "$UPLOAD_ONLY_IPA" "$upload_result_file"
    log "蒲公英发布成功：$INSTALL_URL"
    CURRENT_STEP="发送成功通知"
    send_feishu_notification "success" "$INSTALL_URL" || warn "飞书通知发送失败，主流程继续"
    trap - ERR
    log "仅上传流程执行完成"
    exit 0
  fi

  CURRENT_STEP="检查 Xcode 工程"
  check_tools_and_project
  prepare_container_args
  load_build_metadata
  print_summary

  if is_true "$DRY_RUN"; then
    print_dry_run
    log "DRY RUN 检查完成，没有打包、上传或发送通知"
    exit 0
  fi

  CURRENT_STEP="检查服务配置"
  if [[ "$MODE" == "check" ]]; then
    check_service_config
    log "配置检查通过；未执行网络请求或打包"
    exit 0
  fi

  if ! is_true "$SKIP_UPLOAD"; then
    check_service_config
  elif [[ -n "${FEISHU_WEBHOOK_URL:-}" ]]; then
    require_config FEISHU_REQUEST_TIMEOUT_SECONDS
  fi

  local run_id run_dir archive_path export_path export_options_plist ipa_path
  run_id="$(date '+%Y%m%d_%H%M%S')"
  run_dir="$OUTPUT_DIRECTORY/$run_id"
  archive_path="$run_dir/$XCODE_SCHEME.xcarchive"
  export_path="$run_dir/export"
  export_options_plist="$run_dir/ExportOptions.plist"
  LOG_FILE="$run_dir/build.log"
  mkdir -p "$export_path"
  : > "$LOG_FILE"

  if is_true "${FEISHU_NOTIFY_ON_START:-false}"; then
    send_feishu_notification "start" || warn "飞书通知发送失败，主流程继续"
  fi

  CURRENT_STEP="生成 ExportOptions.plist"
  write_export_options "$export_options_plist"
  archive_app "$archive_path"
  export_ipa "$archive_path" "$export_path" "$export_options_plist"

  CURRENT_STEP="查找导出的 IPA"
  ipa_path="$(find "$export_path" -maxdepth 1 -type f -name '*.ipa' -print -quit)"
  [[ -n "$ipa_path" ]] || fail "导出目录中没有找到 IPA：$export_path"
  log "IPA 已导出：$ipa_path"

  if ! is_true "$SKIP_UPLOAD"; then
    upload_to_pgyer "$ipa_path" "$run_dir/pgyer-result.json"
    log "蒲公英发布成功：$INSTALL_URL"
  else
    log "已按 --skip-upload 跳过蒲公英上传"
  fi

  CURRENT_STEP="发送成功通知"
  send_feishu_notification "success" "$INSTALL_URL" || warn "飞书通知发送失败，主流程继续"
  trap - ERR

  log "全部流程执行完成"
  log "构建目录：$run_dir"
}

main "$@"
