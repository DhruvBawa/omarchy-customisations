"""Exercise the installed files in a temporary home with no Google account."""
import json
import os
from pathlib import Path
import runpy
import subprocess
import tempfile
import time
import unittest

ROOT = Path(__file__).resolve().parent


class CalendarTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.home = Path(temp.name)
        self.env = dict(HOME=temp.name, PATH="/usr/bin:/bin", LANG="C.UTF-8",
                        XDG_CONFIG_HOME=temp.name + "/config", TMUX_TMPDIR=temp.name,
                        CALCURSE_NOTIFY_BIN="/bin/true")
        self.config = self.home / "config/calcurse"
        self.todo = self.home / ".local/share/calcurse/todo"
        self.weekly = self.home / ".local/bin/calcurse-weekly-tasks"
        self.call(ROOT / "install.sh")
        self.call(self.weekly)

    def call(self, *args, status=0):
        result = subprocess.run(args, env=self.env, text=True, capture_output=True, timeout=10)
        self.assertEqual(result.returncode, status, result.stderr)
        return result.stdout

    def test_preserve_then_reset(self):
        original = self.todo.read_text().replace("[0]", "[-0]")
        other = "[-2] Local\n[-3] [Google/list/1] Remote\n"
        self.todo.write_text(original + other)
        self.call(self.weekly)
        self.assertEqual(self.todo.read_text(), original + other)
        state = self.home / ".local/state/calcurse-weekly-tasks/state.json"
        state.write_text(json.dumps({"week": "2000-W01"}))
        self.call(self.weekly, "--context", "timer")
        self.assertEqual(self.todo.read_text(), original.replace("[-0]", "[0]") + other)
        self.assertIn(original + other, [f.read_text() for f in (state.parent / "backups").iterdir()])

    def test_duplicate_ids_leave_data_intact(self):
        path = self.config / "weekly-tasks.json"
        config = json.loads(path.read_text())
        config["tasks"] *= 2
        path.write_text(json.dumps(config))
        before = self.todo.read_bytes()
        self.call(self.weekly, status=1)
        self.assertEqual(self.todo.read_bytes(), before)

    def test_install_refuses_existing_files(self):
        path = self.config / "hooks/post-save"
        path.write_text("existing hook")
        self.call(ROOT / "install.sh", status=1)
        self.assertEqual(path.read_text(), "existing hook")

    def test_failed_sync_preserves_local_save(self):
        fake = self.home / "fake-caldav"
        fake.write_text("#!/bin/sh\necho 'invalid_grant access_token=fakevalue'\nexit 1\n")
        fake.chmod(0o700)
        sync = ROOT / "bin/calcurse-google-sync"
        self.env.update(CALCURSE_CALDAV_BIN=str(fake), CALCURSE_GOOGLE_SYNC_BIN=str(sync))
        self.call(sync, status=77)
        self.call(self.config / "hooks/post-save")
        log = (self.home / ".local/state/calcurse-google/sync.log").read_text()
        self.assertIn("context=save", log)
        self.assertNotIn("fakevalue", log)

    def test_callback(self):
        login = runpy.run_path(str(ROOT / "bin/calcurse-google-login"))
        parse = login["callback_code"]
        self.assertEqual(parse("http://localhost/?code=example123"), ("example123", ""))
        self.assertFalse(parse("https://example.org/?code=example123")[0])

    def test_popup_keys(self):
        tmux = self.home / "tmux"
        tmux.write_text("""#!/bin/sh
if [ "$3" = capture-pane ]; then echo "$SCREEN"; else echo "$@"; fi
""")
        tmux.chmod(0o700)
        self.env["PATH"] = f"{self.home}:/usr/bin:/bin"
        for key, helper in (("q", "q"), ("t", "weekly-add")):
            self.env["SCREEN"] = "Enter a title"
            result = self.call(ROOT / f"bin/calcurse-popup-{helper}", "%0")
            self.assertIn(f"send-keys -l -t %0 {key}", result)
        self.env["SCREEN"] = "Q Quit"
        result = self.call(ROOT / "bin/calcurse-popup-weekly-add", "%0")
        self.assertIn("display-popup", result)

    def test_render_groups(self):
        socket = self.home / "test.sock"
        tmux = ("tmux", "-S", socket)
        (self.config / "conf").write_text("appearance.todoview=hide-completed\n")
        self.todo.write_text("[1] [Google/list/1] Remote\n[9] Local\n[-2] Hidden\n"
                             "[-0] [WeeklyTasks/5-Friday/review] Review\n"
                             "[0] [WeeklyTasks/1-Monday/plan] Plan\n")
        self.call(*tmux, "-f", self.config / "popup-tmux.conf", "new-session",
                  "-d", "-x", "160", "-y", "54", self.home / ".local/libexec/calcurse-pretty")
        self.addCleanup(self.call, *tmux, "kill-server")
        for _ in range(40):
            screen = self.call(*tmux, "capture-pane", "-p")
            if "Remote" in screen:
                break
            time.sleep(0.05)
        labels = ["Local", "WeeklyTasks", "Monday", "[ ] Plan", "Friday", "[X] Review",
                  "Google Tasks", "Remote"]
        screen = screen[screen.index("Local"):]
        for label in labels:
            self.assertIn(label, screen)
        positions = [screen.index(label) for label in labels]
        self.assertEqual(positions, sorted(positions))
        self.assertNotIn("Hidden", screen)
        self.assertNotIn("[Google/", screen)


if __name__ == "__main__":
    unittest.main()
