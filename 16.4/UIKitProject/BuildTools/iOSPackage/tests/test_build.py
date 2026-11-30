"""在临时仓库中验证打包入口；所有构建、上传和通知均使用替身。"""

import json
import os
from pathlib import Path
import shlex
import shutil
import subprocess
import sys
import tempfile
import unittest


class BuildScriptTests(unittest.TestCase):
    """覆盖运行模式、错误传播和 Git 工作区兼容性。"""

    def setUp(self):
        """准备独立仓库及本地替身，避免接触真实服务配置。"""
        self.directory = tempfile.TemporaryDirectory(prefix="foldo-package-test-")
        self.addCleanup(self.directory.cleanup)
        self.root = Path(self.directory.name)
        self.tool = self.root / "tool"
        self.tool.mkdir()
        source = Path(__file__).resolve().parents[1]
        shutil.copy(source / "build.sh", self.tool / "build.sh")
        self.repo = self.root / "repo"
        self.git("init", "-q", str(self.repo))
        self.git("-C", str(self.repo), "-c", "user.name=Test", "-c",
                 "user.email=test@example.invalid", "commit", "-qm", "initial", "--allow-empty")
        (self.repo / "Test.xcworkspace").mkdir()
        self.events = self.root / "events.jsonl"
        self.xcode = self.root / "xcodebuild"
        self.xcode.write_text(f"#!{sys.executable}\n" + '''
import os, pathlib, sys
args = sys.argv[1:]
if "-showBuildSettings" in args:
    if os.environ.get("XCODE_FAIL"):
        sys.exit(65)
    print("    MARKETING_VERSION = 1.2")
    print("    CURRENT_PROJECT_VERSION = 7")
    print("    PRODUCT_BUNDLE_IDENTIFIER = com.example.test")
    print("    CODE_SIGN_STYLE = Automatic")
    print("    DEVELOPMENT_TEAM = TESTTEAM")
    print("    OTHER = padding\\n" * 10000)
    print("    MARKETING_VERSION = 9.9")
elif "-exportArchive" in args:
    output = pathlib.Path(args[args.index("-exportPath") + 1])
    (output / "Test.ipa").touch()
''')
        self.xcode.chmod(0o755)
        (self.tool / "feishu_notify.py").write_text('''
import json, os, sys
with open(os.environ["TEST_EVENTS"], "a") as output:
    output.write(json.dumps(sys.argv[1:]) + "\\n")
sys.exit(int(os.environ.get("NOTIFY_EXIT", "0")))
''')
        (self.tool / "pgyer_upload.py").write_text('''
import json
print(json.dumps({"install_url": "https://example.invalid/test",
                  "build_version": "2.0", "build_number": "9"}))
''')
        self.config = self.tool / "config.local.sh"
        self.config.write_text((source / "config.example.sh").read_text())
        self.config.write_text(self.config.read_text() + "\n" + "\n".join(
            f"{key}={shlex.quote(value)}" for key, value in {
                "PROJECT_ROOT": str(self.repo),
                "XCODE_CONTAINER_PATH": "Test.xcworkspace",
                "XCODE_SCHEME": "Test",
                "DEVELOPMENT_TEAM": "TESTTEAM",
                "EXPECTED_BUNDLE_IDENTIFIER": "com.example.test",
                "XCODEBUILD_COMMAND": str(self.xcode),
                "PYTHON3_COMMAND": sys.executable,
                "PGYER_API_KEY": "dummy",
                "PGYER_INSTALL_PASSWORD": "dummy",
                "FEISHU_WEBHOOK_URL": "https://example.invalid/webhook",
                "OUTPUT_DIRECTORY": str(self.root / "output"),
            }.items()
        ) + "\n")

    def git(self, *args):
        """仅操作临时目录中的 Git 仓库。"""
        return subprocess.run(["git", *args], check=True, capture_output=True, text=True)

    def run_build(self, *args, **environment):
        """通过真实 Bash 入口执行脚本，注入本地替身的控制参数。"""
        return subprocess.run(
            ["/bin/bash", str(self.tool / "build.sh"), *args],
            env={**os.environ, "TEST_EVENTS": str(self.events), **environment},
            capture_output=True, text=True, timeout=30,
        )

    def notifications(self):
        """读取替身记录的通知参数，未调用时返回空列表。"""
        if not self.events.exists():
            return []
        return [json.loads(line) for line in self.events.read_text().splitlines()]

    def append_config(self, text):
        """追加单个用例的配置覆盖，不读取用户本地配置。"""
        with self.config.open("a") as output:
            output.write(text + "\n")

    def test_large_settings_keep_first_value(self):
        """大段输出不会触发 SIGPIPE，并保持只取首个设置值。"""
        result = self.run_build("--dry-run")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("Version：1.2", result.stdout)
        self.assertEqual(self.notifications(), [])

    def test_notify_needs_no_project_and_reports_failure(self):
        """测试通知无需工程配置，发送失败必须返回非零。"""
        self.append_config("unset PROJECT_ROOT XCODEBUILD_COMMAND XCODE_CONTAINER_PATH GIT_COMMIT_COUNT")
        result = self.run_build("--notify-test", NOTIFY_EXIT="7")
        self.assertEqual(result.returncode, 7, result.stderr)
        self.assertEqual(len(self.notifications()), 1)

    def test_upload_needs_no_xcode(self):
        """上传已有 IPA 无需 Xcode 设置，并使用上传结果的版本号。"""
        self.append_config("unset XCODEBUILD_COMMAND XCODE_CONTAINER_PATH DEVELOPMENT_TEAM")
        ipa = self.root / "Existing.ipa"
        ipa.touch()
        result = self.run_build("--upload-only", str(ipa))
        self.assertEqual(result.returncode, 0, result.stderr)
        args = self.notifications()[0]
        self.assertEqual(args[args.index("--version") + 1], "2.0")

    def test_metadata_failure_notifies_once(self):
        """命令替换内的 Xcode 故障保留退出码且只发送一次失败通知。"""
        result = self.run_build(XCODE_FAIL="1")
        self.assertEqual(result.returncode, 65, result.stderr)
        self.assertEqual(len(self.notifications()), 1)
        self.assertIn("failure", self.notifications()[0])

    def test_missing_container_notifies(self):
        """前置工程检查失败也能发送失败通知。"""
        self.append_config("XCODE_CONTAINER_PATH=Missing.xcworkspace")
        result = self.run_build()
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(len(self.notifications()), 1)
        self.assertIn("failure", self.notifications()[0])

    def test_read_only_failures_never_notify(self):
        """检查和预览模式失败时也不发送通知。"""
        for mode in ("--check", "--dry-run"):
            with self.subTest(mode=mode):
                result = self.run_build(mode, XCODE_FAIL="1")
                self.assertEqual(result.returncode, 65, result.stderr)
                self.assertEqual(self.notifications(), [])

    def test_worktree(self):
        """真实 Git worktree 的 .git 文件应通过仓库检查。"""
        worktree = self.root / "worktree"
        self.git("-C", str(self.repo), "worktree", "add", "--detach", str(worktree))
        (worktree / "Test.xcworkspace").mkdir()
        self.assertTrue((worktree / ".git").is_file())
        self.append_config(f"PROJECT_ROOT={shlex.quote(str(worktree))}")
        result = self.run_build("--check")
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_build_success_survives_notification_failure(self):
        """正常构建仍允许通知失败，避免通知状态覆盖打包结果。"""
        result = self.run_build("--skip-upload", NOTIFY_EXIT="7")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(len(self.notifications()), 2)
        self.assertIn("全部流程执行完成", result.stdout)


if __name__ == "__main__":
    unittest.main()
