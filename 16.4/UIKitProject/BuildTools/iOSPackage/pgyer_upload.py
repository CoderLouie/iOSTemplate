#!/usr/bin/env python3
"""使用蒲公英 API 2.0 快速上传 IPA 并等待发布完成。"""

import argparse
import json
import os
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ElementTree


# 解析 IPA 路径和本次更新说明。
def parse_args():
    parser = argparse.ArgumentParser(description="上传 IPA 到蒲公英")
    parser.add_argument("--ipa", required=True, help="需要上传的 IPA 路径")
    parser.add_argument("--description", default="", help="本次更新说明")
    return parser.parse_args()


# 从环境变量读取必填配置，避免 API Key 出现在命令行和构建日志中。
def require_env(name):
    value = os.environ.get(name, "").strip()
    if not value:
        raise RuntimeError(f"缺少配置 {name}")
    return value


# 调用蒲公英 JSON API，并统一处理 HTTP、网络和 JSON 错误。
def request_json(url, timeout_seconds, form_data=None, query_data=None):
    if query_data:
        url = f"{url}?{urllib.parse.urlencode(query_data)}"
    body = None
    headers = {"Accept": "application/json"}
    if form_data is not None:
        body = urllib.parse.urlencode(form_data).encode("utf-8")
        headers["Content-Type"] = "application/x-www-form-urlencoded"

    request = urllib.request.Request(url, data=body, headers=headers)
    try:
        with urllib.request.urlopen(request, timeout=timeout_seconds) as response:
            raw_body = response.read().decode("utf-8", errors="replace")
    except urllib.error.HTTPError as error:
        response_body = error.read().decode("utf-8", errors="replace")
        raise RuntimeError(f"蒲公英返回 HTTP {error.code}: {response_body[:500]}") from None
    except urllib.error.URLError as error:
        raise RuntimeError(f"无法连接蒲公英：{error.reason}") from None

    try:
        return json.loads(raw_body)
    except json.JSONDecodeError:
        raise RuntimeError(f"蒲公英返回了非 JSON 响应：{raw_body[:500]}") from None


# 请求蒲公英 COS 上传地址和临时签名参数。
def request_upload_token(args, settings):
    form_data = {
        "_api_key": settings["api_key"],
        "buildType": "ipa",
        "buildInstallType": settings["install_type"],
        "buildUpdateDescription": args.description,
    }
    if settings["install_password"]:
        form_data["buildPassword"] = settings["install_password"]
    if settings["oversea"]:
        form_data["oversea"] = settings["oversea"]
    if settings["channel_shortcut"]:
        form_data["buildChannelShortcut"] = settings["channel_shortcut"]

    result = request_json(
        settings["get_token_url"],
        settings["request_timeout"],
        form_data=form_data,
    )
    if result.get("code") != 0 or not isinstance(result.get("data"), dict):
        raise RuntimeError(f"获取上传凭证失败：{result.get('message') or result}")
    return result["data"]


# 从 COS XML 响应中提取安全的错误字段，避免输出临时签名和密钥。
def format_cos_error(http_code, response_body, curl_error=""):
    fields = []
    if response_body.strip():
        try:
            root = ElementTree.fromstring(response_body)
            for name in ("Code", "Message", "RequestId", "Resource"):
                value = root.findtext(name)
                if value:
                    fields.append(f"{name}={value}")
        except ElementTree.ParseError:
            safe_body = " ".join(response_body.strip().split())[:500]
            if safe_body:
                fields.append(f"Body={safe_body}")
    if curl_error.strip():
        fields.append(f"curl={curl_error.strip()[:500]}")
    detail = ", ".join(fields) if fields else "无响应正文"
    return f"COS 返回 HTTP {http_code}: {detail}"


# 判断 COS 上传错误是否属于可以安全重试的临时网络或服务错误。
def should_retry_upload(curl_exit, http_code):
    retryable_curl_exits = {5, 6, 7, 18, 28, 35, 52, 55, 56, 92}
    retryable_http_codes = {"408", "429", "500", "502", "503", "504"}
    return curl_exit in retryable_curl_exits or http_code in retryable_http_codes


# 使用系统 curl 将大体积 IPA 以流式 multipart 方式上传到 COS。
def upload_ipa_to_cos(args, token_data, settings):
    endpoint = token_data.get("endpoint", "")
    params = token_data.get("params") or {}
    upload_key = params.get("key") or token_data.get("key", "")
    signature = params.get("signature", "")
    security_token = params.get("x-cos-security-token", "")
    if not endpoint or not upload_key or not signature or not security_token:
        raise RuntimeError("蒲公英上传凭证缺少 endpoint、key、signature 或 security token")

    with tempfile.TemporaryDirectory(prefix="pgyer-cos-upload-") as temp_directory:
        response_path = os.path.join(temp_directory, "cos-response.txt")
        command = [
            settings["curl_command"],
            "--silent",
            "--show-error",
            "--output",
            response_path,
            "--write-out",
            "%{http_code}",
            "--connect-timeout",
            str(settings["request_timeout"]),
            "--max-time",
            str(settings["upload_timeout"]),
            "--form-string",
            f"key={upload_key}",
            "--form-string",
            f"signature={signature}",
            "--form-string",
            f"x-cos-security-token={security_token}",
            "--form-string",
            f"x-cos-meta-file-name={os.path.basename(args.ipa)}",
            "--form",
            f"file=@{args.ipa}",
            endpoint,
        ]

        last_error = ""
        for attempt in range(1, settings["upload_max_retries"] + 1):
            if attempt > 1:
                print(
                    f"正在进行第 {attempt}/{settings['upload_max_retries']} 次上传尝试……",
                    file=sys.stderr,
                )
            with open(response_path, "w", encoding="utf-8"):
                pass
            completed = subprocess.run(command, capture_output=True, text=True, check=False)
            http_code = completed.stdout.strip() or "000"
            try:
                with open(response_path, "r", encoding="utf-8", errors="replace") as response_file:
                    response_body = response_file.read(4096)
            except FileNotFoundError:
                response_body = ""

            if completed.returncode == 0 and http_code == "204":
                return token_data.get("key") or upload_key

            last_error = format_cos_error(
                http_code,
                response_body,
                completed.stderr,
            )
            if attempt >= settings["upload_max_retries"] or not should_retry_upload(
                completed.returncode, http_code
            ):
                break
            time.sleep(attempt * 2)

        raise RuntimeError(f"上传 IPA 文件失败：{last_error}")


# 轮询蒲公英发布结果；1247 表示仍在发布，0 表示发布完成。
def wait_for_publish(build_key, settings):
    deadline = time.monotonic() + settings["publish_timeout"]
    while time.monotonic() < deadline:
        result = request_json(
            settings["build_info_url"],
            settings["request_timeout"],
            query_data={"_api_key": settings["api_key"], "buildKey": build_key},
        )
        code = result.get("code")
        if code == 0 and isinstance(result.get("data"), dict):
            return result["data"]
        if code != 1247:
            raise RuntimeError(f"蒲公英发布失败：{result.get('message') or result}")
        print("蒲公英仍在发布，稍后继续查询……", file=sys.stderr)
        time.sleep(settings["poll_interval"])
    raise RuntimeError(f"等待蒲公英发布超时（{settings['publish_timeout']} 秒）")


# 汇总环境变量，并执行获取凭证、上传和轮询三个步骤。
def main():
    args = parse_args()
    ipa_path = os.path.abspath(os.path.expanduser(args.ipa))
    if not os.path.isfile(ipa_path):
        raise RuntimeError(f"找不到 IPA：{ipa_path}")
    args.ipa = ipa_path

    settings = {
        "api_key": require_env("PGYER_API_KEY"),
        "install_type": require_env("PGYER_INSTALL_TYPE"),
        "install_password": os.environ.get("PGYER_INSTALL_PASSWORD", "").strip(),
        "oversea": os.environ.get("PGYER_OVERSEA", "").strip(),
        "channel_shortcut": os.environ.get("PGYER_CHANNEL_SHORTCUT", "").strip(),
        "get_token_url": require_env("PGYER_GET_TOKEN_URL"),
        "build_info_url": require_env("PGYER_BUILD_INFO_URL"),
        "install_base_url": require_env("PGYER_INSTALL_BASE_URL").rstrip("/"),
        "poll_interval": int(require_env("PGYER_POLL_INTERVAL_SECONDS")),
        "publish_timeout": int(require_env("PGYER_PUBLISH_TIMEOUT_SECONDS")),
        "request_timeout": int(require_env("PGYER_REQUEST_TIMEOUT_SECONDS")),
        "upload_timeout": int(require_env("PGYER_UPLOAD_TIMEOUT_SECONDS")),
        "upload_max_retries": int(require_env("PGYER_UPLOAD_MAX_RETRIES")),
        "curl_command": require_env("CURL_COMMAND"),
    }
    if settings["install_type"] not in {"1", "2", "3"}:
        raise RuntimeError("PGYER_INSTALL_TYPE 只能是 1、2 或 3")
    if settings["install_type"] == "2" and not settings["install_password"]:
        raise RuntimeError("密码安装模式下必须填写 PGYER_INSTALL_PASSWORD")
    if settings["upload_max_retries"] < 1:
        raise RuntimeError("PGYER_UPLOAD_MAX_RETRIES 必须大于或等于 1")

    print("正在获取蒲公英上传凭证……", file=sys.stderr)
    token_data = request_upload_token(args, settings)
    print("正在上传 IPA 到蒲公英存储……", file=sys.stderr)
    build_key = upload_ipa_to_cos(args, token_data, settings)
    print("IPA 上传完成，正在等待蒲公英发布……", file=sys.stderr)
    build_info = wait_for_publish(build_key, settings)

    shortcut = str(build_info.get("buildShortcutUrl", "")).strip()
    if not shortcut:
        raise RuntimeError("蒲公英发布成功，但响应中没有 buildShortcutUrl")
    install_url = f"{settings['install_base_url']}/{shortcut.lstrip('/')}"
    result = {
        "install_url": install_url,
        "build_key": build_info.get("buildKey", build_key),
        "build_name": build_info.get("buildName", ""),
        "build_version": build_info.get("buildVersion", ""),
        "build_number": build_info.get("buildVersionNo", ""),
    }
    print(json.dumps(result, ensure_ascii=False))


if __name__ == "__main__":
    try:
        main()
    except (RuntimeError, ValueError) as error:
        print(f"蒲公英上传失败：{error}", file=sys.stderr)
        sys.exit(1)
