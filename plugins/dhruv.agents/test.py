"""Exercise the packaged Omarchy scanner with fake Codex homes and RPC replies."""
import json
from datetime import datetime, timedelta, timezone
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parent
STOCK = Path("/usr/share/omarchy")
UPDATE = ROOT / "build/dhruv.agents/bin/omarchy-agent-usage-update"


class AccountTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.home = Path(temp.name)
        self.usage = self.home / "state/omarchy/agents/usage"
        commands = self.home / "bin"
        commands.mkdir()
        (self.home / "shell").symlink_to(STOCK / "shell")
        collector = "omarchy-agent-usage-codex"
        (commands / collector).symlink_to(STOCK / "bin" / collector)
        self.env = dict(HOME=temp.name, OMARCHY_PATH=temp.name, PATH=f"{commands}:/usr/bin:/bin",
                        XDG_STATE_HOME=str(self.home / "state"), CODEX_HOME="/unused")
        updater = commands / "omarchy-agent-usage-update"
        updater.write_text('#!/bin/bash\necho "$@" > "$HOME/args"\n')
        updater.chmod(0o700)
        fake = commands / "codex"
        fake.write_text("""#!/usr/bin/python3
import json, os, sys
for line in sys.stdin:
    msg = json.loads(line)
    if "id" not in msg:
        continue
    reply = {"id": msg["id"], "result": {}}
    if msg["method"] == "account/read":
        reply["error"] = {"message": "metadata unavailable"}
    if msg["method"] == "account/rateLimits/read":
        if os.getenv("OFFLINE"):
            reply["error"] = {"message": "offline"}
        else:
            percent = 17 if os.environ["CODEX_HOME"].endswith(".codex") else 62
            reply["result"] = {"rateLimits": {"primary": {"usedPercent": percent}}}
    print(json.dumps(reply), flush=True)
""")
        fake.chmod(0o700)

    def session(self, directory, tokens, percent, age=0, folder="sessions"):
        path = self.home / directory / folder
        path.mkdir(parents=True, exist_ok=True)
        stamp = datetime.now(timezone.utc) - timedelta(minutes=age)
        events = [
            {"type": "session_meta", "payload": {"id": directory, "model_provider": "openai"}},
            {"type": "event_msg", "payload": {"type": "token_count",
             "info": {"last_token_usage": {"input_tokens": tokens}},
             "rate_limits": {"primary": {"used_percent": percent, "window_minutes": 300}}}},
        ]
        with (path / "sample.jsonl").open("w") as file:
            for event in events:
                print(json.dumps(dict(event, timestamp=stamp.isoformat())), file=file)

    def update(self, *args, status=0):
        proc = subprocess.run([UPDATE, *args], env=self.env, capture_output=True,
                              text=True, timeout=12)
        self.assertEqual(proc.returncode, status, proc.stderr)

    def record(self, account):
        return json.loads((self.usage / (account + ".json")).read_text())

    def test_two_homes_and_optional_metadata_failure(self):
        self.session(".codex", 22, 1)
        self.session(".codex-work", 85, 2)
        for mode in ("--force", "--limits-only"):
            self.update(mode)
            for account, tokens, percent in (("codex", 22, .17), ("codexwork", 85, .62)):
                record = self.record(account)
                self.assertEqual(record["todayTotalTokens"], tokens)
                self.assertEqual(record["limits"][0]["percent"], percent)
                self.assertFalse(record["limitsStale"])
        self.assertEqual((self.home / "args").read_text().strip(),
                         "--except codex --except codexwork --limits-only")

    def test_newest_snapshot_in_same_home(self):
        self.env["OFFLINE"] = "1"
        self.session(".codex-work", 10, 33, 10)
        self.session(".codex-work", 20, 55, 2, "archived_sessions")
        self.session(".codex", 12, 92)
        self.update("codexwork")
        record = self.record("codexwork")
        self.assertTrue(record["limitsStale"])
        self.assertEqual(record["limits"][0]["percent"], .55)
        self.assertFalse((self.usage / "codex.json").exists())

    def test_expired_and_future_snapshots(self):
        self.env["OFFLINE"] = "1"
        self.session(".codex", 11, 36, 31)
        self.session(".codex", 17, 80, -2, "archived_sessions")
        self.update("--except", "codexwork")
        self.assertEqual(self.record("codex")["limits"], [])
        self.assertFalse((self.usage / "codexwork.json").exists())

    def test_missing_home(self):
        self.update("codexwork")
        self.assertFalse(self.record("codexwork")["ready"])
        self.assertFalse((self.home / ".codex-work").exists())

    def test_invalid_arguments_preserve_records(self):
        self.update("codex")
        before = self.record("codex")
        self.update("--except", status=1)
        self.assertEqual(before, self.record("codex"))

    def test_failed_collector_preserves_record(self):
        self.update("codex")
        before = self.record("codex")
        (self.home / "bin/omarchy-agent-usage-codex").unlink()
        self.update("codex", status=1)
        self.assertEqual(before, self.record("codex"))


if __name__ == "__main__":
    unittest.main()
