import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest


class ThemeHookTest(unittest.TestCase):
    def setUp(self):
        home = tempfile.TemporaryDirectory()
        self.addCleanup(home.cleanup)
        self.home = Path(home.name)
        self.state = self.home / ".local/state/omarchy"
        self.source = self.state / "current/theme/vscode-theme.json"
        self.source.parent.mkdir(parents=True)
        self.source.write_text('{"type":"dark"}')
        self.manifest = self.home / ".vscode-oss/extensions/omarchy-theme/package.json"
        self.manifest.parent.mkdir(parents=True)
        self.original = json.dumps({"contributes": {"themes": [
            {"label": "Other"}, {"label": "Omarchy", "path": "./themes/omarchy-color-theme.json"}
        ]}})
        self.manifest.write_text(self.original)
        self.live = self.manifest.parent / "themes/omarchy-live-color-theme.json"
        self.backup = self.state / "backups/codium-live-theme-package.json"

    def run_hook(self, success=True):
        result = subprocess.run(
            ["bash", Path(__file__).with_name("codium-live-theme"), "example"],
            env={**os.environ, "HOME": str(self.home)}, capture_output=True, text=True,
        )
        self.assertEqual(result.returncode == 0, success, result.stderr)

    def test_theme_switch_preserves_watched_file_and_first_backup(self):
        self.run_hook()
        with self.live.open() as watched:
            self.assertEqual(watched.read(), self.source.read_text())
            self.source.parent.rename(self.state / "previous")
            self.source.parent.mkdir()
            self.source.write_text('{"type":"light"}')
            # Omarchy generates a fresh extension manifest before each hook.
            self.manifest.write_text(self.original.replace('"Omarchy"', '"Omarchy", "uiTheme":"vs"'))
            self.run_hook()
            watched.seek(0)
            self.assertEqual(watched.read(), self.source.read_text())
        other, theme = json.loads(self.manifest.read_text())["contributes"]["themes"]
        self.assertEqual(other, {"label": "Other"})
        self.assertTrue(theme["_watch"])
        self.assertEqual(theme["uiTheme"], "vs")
        self.assertEqual(self.manifest.parent / theme["path"], self.live)
        self.assertEqual(self.backup.read_text(), self.original)

    def test_invalid_json_preserves_working_theme(self):
        self.run_hook()
        previous = self.live.read_text()
        self.source.write_text("{")
        self.run_hook(success=False)
        self.assertEqual(self.live.read_text(), previous)

    def test_skip_disabled_or_external_themes(self):
        for marker in (self.state / "toggles/skip-codium-theme-changes",
                       self.source.with_name("vscode.json")):
            with self.subTest(marker=marker.name):
                marker.parent.mkdir(exist_ok=True)
                marker.touch()
                self.run_hook()
                self.assertFalse(self.live.exists())
                self.assertFalse(self.backup.exists())
                self.assertEqual(self.manifest.read_text(), self.original)
                marker.unlink()

    def test_unchanged_theme_is_not_rewritten(self):
        self.run_hook()
        for path in (self.live, self.manifest):
            os.utime(path, (1, 1))
        self.run_hook()
        for path in (self.live, self.manifest):
            self.assertEqual(path.stat().st_mtime, 1)


if __name__ == "__main__":
    unittest.main()
