"""Use only the example Compose file and simulated RDP arguments."""
from copy import deepcopy
import io
import json
from pathlib import Path
import runpy
import subprocess
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parent
validate = runpy.run_path(str(ROOT / "security/check-config.py"))["validate"]
RDP = str(ROOT / "secure-rdp/xfreerdp3")
filter_args = runpy.run_path(RDP)["filter_args"]


class ConfigTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.config = json.loads(subprocess.check_output([
            "docker-compose", "-f", ROOT / "example.compose.yaml", "config", "--format", "json",
        ]))

    def test_example(self):
        validate(self.config)

    def test_reject_changed_restrictions(self):
        changes = [
            ("privileged", True), ("pid", "host"), ("ipc", "host"), ("network_mode", "host"),
            ("cap_add", ["SYS_ADMIN"]), ("devices", []), ("volumes", []),
            ("environment", {"SAMBA": "Y", "PROTECT": "Y"}),
            ("environment", {"SAMBA": "N", "PROTECT": "N"}),
            ("ports", [{"host_ip": "0.0.0.0", "target": 3389}]),
            ("ports", [{"host_ip": "127.0.0.1", "target": 5900}]),
            ("networks", {"default": {}, "other": {}}),
        ]
        for key, value in changes:
            with self.subTest(key=key, value=value), self.assertRaises(SystemExit):
                config = deepcopy(self.config)
                config["services"]["windows"][key] = value
                validate(config)

    def test_bridge_must_match_firewall(self):
        config = deepcopy(self.config)
        config["networks"]["default"]["driver_opts"].clear()
        with self.assertRaises(SystemExit):
            validate(config)


class RdpTest(unittest.TestCase):
    args = ["/u:example", "/p:dummy:value", "/v:127.0.0.1:3389", "-grab-keyboard",
            "/sound", "/microphone", "/clipboard", "/cert:ignore", "/title:Windows VM - Omarchy",
            "/dynamic-resolution", "/gfx:AVC444", "/floatbar:sticky:off,default:visible,show:fullscreen",
            "/scale:140"]

    def test_stdin_only(self):
        with patch("sys.argv", [RDP, "/args-from:stdin"]), \
                patch("sys.stdin", io.StringIO("\n".join(self.args) + "\n")), \
                patch("subprocess.run") as client, self.assertRaises(SystemExit) as result:
            client.return_value.returncode = 0
            runpy.run_path(RDP, run_name="__main__")
        self.assertEqual(result.exception.code, 0)
        self.assertEqual(client.call_args.args[0], ["/usr/bin/xfreerdp3", "/args-from:stdin"])
        sent = client.call_args.kwargs["input"].splitlines()
        for arg in ("/p:dummy:value", "/sound", "-clipboard", "-drives", "-home-drive", "/cert:tofu"):
            self.assertIn(arg, sent)
        for arg in ("/clipboard", "/microphone", "/cert:ignore"):
            self.assertNotIn(arg, sent)

    def test_reject_unexpected_options(self):
        for arg in ("/drive:extra,/tmp", "/v:example.invalid", "/p:duplicate", "/u:x\n/clipboard"):
            with self.subTest(arg=arg), self.assertRaises(SystemExit):
                filter_args(self.args + [arg])


if __name__ == "__main__":
    unittest.main()
