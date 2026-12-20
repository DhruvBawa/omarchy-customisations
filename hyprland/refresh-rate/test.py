"""Use Omarchy's power detector with synthetic sysfs files and a fake compositor."""
import json
import os
from pathlib import Path
import subprocess
import tempfile
import time
import unittest

SCRIPT = Path(__file__).resolve().with_name("refresh-rate-on-power")


class RefreshTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.env = dict(PATH=f"{self.root}:/usr/share/omarchy/bin:/usr/bin",
                        HOME=temp.name, XDG_RUNTIME_DIR=temp.name,
                        OMARCHY_POWER_SUPPLY_PATH=temp.name + "/power")
        self.ac = self.root / "power/AC"
        self.ac.mkdir(parents=True)
        (self.ac / "type").write_text("Mains\n")
        (self.ac / "online").write_text("0\n")
        self.panel = dict(name="eDP-1", width=2880, height=1800, refreshRate=120,
                          availableModes=["2880x1800@60.00Hz", "2880x1800@120.00Hz"])
        self.log = self.root / "changes"
        self.stub("hyprctl", """
case "$1" in
    monitors) cat "$HOME/monitors" ;;
    eval) echo "$2" >> "$HOME/changes"; echo ok ;;
    *) exit 1 ;;
esac
""")
        self.stub("upower", 'exit 1')

    def stub(self, name, body):
        path = self.root / name
        path.write_text("#!/bin/bash\n" + body + "\n")
        path.chmod(0o700)

    def monitors(self):
        external = dict(self.panel, name="DP-1")
        (self.root / "monitors").write_text(json.dumps([external, self.panel]))

    def invoke(self, *args, status=0):
        self.monitors()
        result = subprocess.run([SCRIPT, *args], env=self.env, timeout=4,
                                text=True, capture_output=True)
        self.assertEqual(result.returncode, status, result.stderr)
        return result.stdout

    def test_default_is_read_only(self):
        self.assertIn("target 60 Hz", self.invoke())
        self.assertFalse(self.log.exists())

    def test_battery(self):
        self.invoke("--once")
        self.assertEqual(self.log.read_text().strip(),
                         'hl.monitor({ output = "eDP-1", mode = "2880x1800@60" })')

    def test_external_power(self):
        self.panel["refreshRate"] = 60
        (self.ac / "online").write_text("1\n")
        self.invoke("--once")
        self.assertIn("2880x1800@120", self.log.read_text())

    def test_same_mode(self):
        self.panel["refreshRate"] = 59.99
        self.invoke("--once")
        self.assertFalse(self.log.exists())

    def test_inactive_or_resized_panel(self):
        self.panel["disabled"] = True
        self.invoke("--once")
        self.panel.update(disabled=False, width=1920)
        self.invoke("--once")
        self.assertFalse(self.log.exists())

    def test_missing_mode(self):
        self.panel["availableModes"] = ["2880x1800@120.00Hz"]
        self.invoke("--once", status=1)
        self.assertFalse(self.log.exists())

    def test_watcher_and_duplicate_start(self):
        self.monitors()
        self.stub("upower", """
echo 1 > "$HOME/power/AC/online"
sed -i 's/"refreshRate": 120/"refreshRate": 60/g' "$HOME/monitors"
echo change
""")
        with subprocess.Popen([SCRIPT, "--watch"], env=self.env, start_new_session=True) as proc:
            try:
                for _ in range(100):
                    if self.log.exists() and len(self.log.read_text().splitlines()) >= 2:
                        break
                    time.sleep(0.02)
                self.invoke("--watch")
                lines = self.log.read_text().splitlines()
                self.assertEqual(len(lines), 2)
                self.assertIn("@60", lines[0])
                self.assertIn("@120", lines[1])
            finally:
                if proc.poll() is None:
                    os.killpg(proc.pid, 15)


if __name__ == "__main__":
    unittest.main()
