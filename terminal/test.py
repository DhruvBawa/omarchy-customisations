"""Exercise terminal overrides without opening a terminal or contacting Hyprland."""
import json
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parent


class TerminalTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.home = Path(tmp.name)
        self.env = dict(HOME=tmp.name, PATH=f"{tmp.name}:/usr/bin")
        self.stub("hyprctl", """
case "$1" in
  clients) cat "$HOME/clients" ;;
  monitors) cat "$HOME/monitors" ;;
  dispatch) echo "$2" >> "$HOME/actions" ;;
  *) exit 1 ;;
esac
""")
        self.stub("omarchy-launch-tui", """
printf '%s\\n' "$@" > "$HOME/launch"
cp "$HOME/new" "$HOME/clients"
""")
        self.stub("notify-send", "exit 0")
        self.client = dict(address="0xabc", size=[900, 600], initialClass="calendar",
                           workspace={"name": "special:calendar"})
        self.monitor = dict(x=-1440, y=100, width=2880, scale=2, reserved=[0, 34, 0, 0],
                            focused=True, specialWorkspace={"name": ""})

    def stub(self, name, body):
        path = self.home / name
        path.write_text("#!/bin/bash\n" + body + "\n")
        path.chmod(0o700)

    def call(self, *args, status=0):
        proc = subprocess.run(args, env=self.env, cwd=ROOT, capture_output=True,
                              text=True, timeout=7)
        self.assertEqual(proc.returncode, status, proc.stderr)
        return proc.stdout

    def popup(self, clients):
        for name, value in (("clients", clients), ("new", [self.client]), ("monitors", [self.monitor])):
            (self.home / name).write_text(json.dumps(value))
        self.call("./omarchy-tui-popup", "calendar", "calendar", "example", "two words")
        return (self.home / "actions").read_text().splitlines()

    def test_existing_popup_on_scaled_monitor(self):
        actions = self.popup([self.client])
        self.assertIn('x = -1170, y = 146, window = "address:0xabc"', actions[0])
        self.assertEqual(actions[1:], ['hl.dsp.workspace.toggle_special("calendar")'])
        self.assertFalse((self.home / "launch").exists())

    def test_wide_window_clamped_to_monitor(self):
        self.client["size"][0] = 1600
        self.assertIn("x = -1440,", self.popup([self.client])[0])

    def test_visible_workspace_stays_open_on_launch(self):
        self.monitor["specialWorkspace"]["name"] = "special:calendar"
        other = dict(self.client, workspace={"name": "1"})
        self.assertEqual(len(self.popup([other])), 1)
        self.assertEqual((self.home / "launch").read_text().splitlines(),
                         ["--app-id=calendar", "example", "two words"])

    def test_hidden_workspace_revealed_on_launch(self):
        self.assertEqual(self.popup([])[-1], 'hl.dsp.workspace.toggle_special("calendar")')

    def test_invalid_workspace(self):
        self.call("./omarchy-tui-popup", 'bad"name', "calendar", "example", status=2)
        self.assertFalse((self.home / "launch").exists())

    def test_codex_homes(self):
        self.stub("direnv", "exit 0")
        self.stub("codex", 'printf "%s|%s|%s" "$CODEX_HOME" "$#" "$1"')
        for command, directory in (("codex-personal", ".codex"), ("codexwork", ".codex-work")):
            result = self.call("bash", "--norc", "-c",
                               'source ./bashrc.sh; CODEX_HOME=original; "$1" "two words"; echo "|$CODEX_HOME"',
                               "test", command)
            self.assertEqual(result.strip(), f"{self.home}/{directory}|1|two words|original")

    def test_kitty_config(self):
        self.call("kitty", "+runpy", """
from kitty.config import load_config
config = load_config("kitty.conf")
assert config.cursor_trail == 1 and config.cursor_trail_decay == (0.18, 0.45)
assert not config.window_alert_on_bell
""")


if __name__ == "__main__":
    unittest.main()
