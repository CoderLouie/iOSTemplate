#!/usr/bin/env python3
"""发送 iOS 构建状态到飞书群自定义机器人。"""

import argparse
import base64
import hashlib
import hmac
import json
import os
import sys
import time
import urllib.error
import urllib.request


# 解析命令行参数，非密钥信息通过参数传入，Webhook 和签名密钥从环境变量读取。
def parse_args():
    parser = argparse.ArgumentParser(description="发送飞书 iOS 构建通知")
    parser.add_argument("--status", required=True, choices=("start", "success", "failure"))
    parser.add_argument("--app", required=True, help="应用名称")
    parser.add_argument("--branch", required=True, help="Git 分支")
    parser.add_argument("--version", required=True, help="Version")
    parser.add_argument("--build", required=True, help="Build")
    parser.add_argument("--update-desc", dest="update_description", default="-", help="本次更新明细")
    parser.add_argument("--install-url", default="", help="蒲公英安装地址")
    parser.add_argument("--error-message", default="", help="失败原因")
    parser.add_argument("--event-time", default="", help="消息展示时间")
    return parser.parse_args()


# 根据飞书自定义机器人规范生成可选的签名字段。
def create_signature(secret):
    timestamp = str(int(time.time()))
    string_to_sign = f"{timestamp}\n{secret}"
    digest = hmac.new(
        string_to_sign.encode("utf-8"), digestmod=hashlib.sha256
    ).digest()
    return timestamp, base64.b64encode(digest).decode("utf-8")


# 将过长文本截断，避免卡片超过飞书消息大小限制。
def truncate_text(value, limit=1800):
    if len(value) <= limit:
        return value
    return value[: limit - 16] + "\n……内容已截断"


# 生成飞书互动卡片，成功消息会附带蒲公英安装按钮。
def build_card(args):
    status_style = {
        "start": ("blue", f"【{args.app}】开始打包", "构建任务已启动"),
        "success": ("green", f"【{args.app}】打包成功", "构建与上传已完成"),
        "failure": ("red", f"【{args.app}】打包失败", "构建任务执行失败"),
    }
    template, title, status_text = status_style[args.status]
    event_time = args.event_time or time.strftime("%Y-%m-%d %H:%M:%S")

    elements = [
        {
            "tag": "div",
            "text": {
                "tag": "lark_md",
                "content": f"**状态：** {status_text}",
            },
        },
        {"tag": "hr"},
        {
            "tag": "div",
            "fields": [
                {
                    "is_short": True,
                    "text": {"tag": "lark_md", "content": f"**应用**\n{args.app}"},
                },
                {
                    "is_short": True,
                    "text": {"tag": "lark_md", "content": f"**分支**\n{args.branch}"},
                },
                {
                    "is_short": True,
                    "text": {
                        "tag": "lark_md",
                        "content": f"**Version**\n{args.version}",
                    },
                },
                {
                    "is_short": True,
                    "text": {"tag": "lark_md", "content": f"**Build**\n{args.build}"},
                },
            ],
        },
        {
            "tag": "div",
            "text": {
                "tag": "lark_md",
                "content": f"**更新明细**\n{truncate_text(args.update_description)}",
            },
        },
    ]

    if args.status == "failure" and args.error_message:
        elements.append(
            {
                "tag": "div",
                "text": {
                    "tag": "lark_md",
                    "content": f"**失败步骤/原因**\n{truncate_text(args.error_message, 1000)}",
                },
            }
        )

    if args.status == "success" and args.install_url:
        elements.append(
            {
                "tag": "action",
                "actions": [
                    {
                        "tag": "button",
                        "text": {"tag": "plain_text", "content": "安装测试包"},
                        "url": args.install_url,
                        "type": "primary",
                    }
                ],
            }
        )

    elements.append(
        {
            "tag": "note",
            "elements": [
                {"tag": "plain_text", "content": f"时间：{event_time}"}
            ],
        }
    )

    return {
        "msg_type": "interactive",
        "card": {
            "config": {"wide_screen_mode": True},
            "header": {
                "template": template,
                "title": {"tag": "plain_text", "content": title},
            },
            "elements": elements,
        },
    }


# 判断飞书响应是否表示发送成功，同时兼容新旧响应字段名称。
def response_succeeded(response_data):
    if not response_data:
        return True
    if response_data.get("code") == 0:
        return True
    if response_data.get("StatusCode") == 0:
        return True
    return False


# 通过标准库发送 Webhook，避免额外安装 requests 等第三方依赖。
def send_webhook(webhook_url, payload, timeout_seconds):
    request = urllib.request.Request(
        webhook_url,
        data=json.dumps(payload, ensure_ascii=False).encode("utf-8"),
        headers={"Content-Type": "application/json; charset=utf-8"},
        method="POST",
    )
    try:
        with urllib.request.urlopen(request, timeout=timeout_seconds) as response:
            raw_body = response.read().decode("utf-8", errors="replace")
    except urllib.error.HTTPError as error:
        body = error.read().decode("utf-8", errors="replace")
        raise RuntimeError(f"飞书返回 HTTP {error.code}: {truncate_text(body, 500)}") from None
    except urllib.error.URLError as error:
        raise RuntimeError(f"无法连接飞书：{error.reason}") from None

    if not raw_body.strip():
        return
    try:
        response_data = json.loads(raw_body)
    except json.JSONDecodeError:
        raise RuntimeError(f"飞书返回了非 JSON 响应：{truncate_text(raw_body, 500)}") from None
    if not response_succeeded(response_data):
        message = response_data.get("msg") or response_data.get("StatusMessage") or raw_body
        raise RuntimeError(f"飞书拒绝消息：{truncate_text(str(message), 500)}")


# 校验配置、生成卡片并发送消息。
def main():
    args = parse_args()
    webhook_url = os.environ.get("FEISHU_WEBHOOK_URL", "").strip()
    sign_secret = os.environ.get("FEISHU_SIGN_SECRET", "").strip()
    timeout_seconds = int(os.environ.get("FEISHU_REQUEST_TIMEOUT_SECONDS", "15"))

    if not webhook_url.startswith(("https://", "http://")):
        raise RuntimeError("FEISHU_WEBHOOK_URL 不是有效的 HTTP/HTTPS 地址")

    payload = build_card(args)
    if sign_secret:
        timestamp, signature = create_signature(sign_secret)
        payload["timestamp"] = timestamp
        payload["sign"] = signature

    send_webhook(webhook_url, payload, timeout_seconds)
    print("飞书通知发送成功")


if __name__ == "__main__":
    try:
        main()
    except (RuntimeError, ValueError) as error:
        print(f"飞书通知发送失败：{error}", file=sys.stderr)
        sys.exit(1)
