"""Run WirePlumber's BlueZ rule matcher against synthetic device properties."""
import json
from pathlib import Path
import subprocess
import tempfile
import unittest

import gi
from install import install

gi.require_version("Wp", "0.5")
from gi.repository import Wp

Wp.init(Wp.InitFlags.ALL)
SPEAKER = "bluez_card.02_00_00_00_00_01"


class VolumeRuleTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.home = Path(temp.name)
        self.path = install(SPEAKER, self.home)
        config = json.loads(subprocess.check_output(["spa-json-dump", self.path]))
        self.rules = Wp.SpaJson.new_from_string(json.dumps(config["monitor.bluez.rules"]))

    def volume_profiles(self, name):
        props = Wp.Properties.new_empty()
        props.set("device.name", name)
        props.set("bluez5.hw-volume", '["a2dp_sink"]')
        Wp.json_utils_match_rules_update_properties(self.rules, props)
        return json.loads(props.get("bluez5.hw-volume"))

    def test_speaker_uses_software_volume(self):
        self.assertEqual(self.volume_profiles(SPEAKER), [])

    def test_other_devices_keep_their_settings(self):
        for name in ("bluez_card.02_00_00_00_00_02", "alsa_card.example"):
            with self.subTest(name=name):
                self.assertEqual(self.volume_profiles(name), ["a2dp_sink"])

    def test_wildcards_rejected(self):
        with self.assertRaises(ValueError):
            install("~bluez_card.*", self.home)

    def test_existing_rule_preserved(self):
        original = self.path.read_text()
        with self.assertRaises(FileExistsError):
            install("bluez_card.02_00_00_00_00_02", self.home)
        self.assertEqual(self.path.read_text(), original)


if __name__ == "__main__":
    unittest.main()
