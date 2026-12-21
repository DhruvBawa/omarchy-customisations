import json
from pathlib import Path
import runpy
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

HELPER = Path(sys.argv.pop(1)) if len(sys.argv) > 1 else Path(__file__).resolve().parents[1] / "note-files.py"


class NotesTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.folder = Path(tmp.name) / "notes"

    def request(self, action, name="notes.md", text="", **extra):
        data = dict(action=action, name=name, text=text, **extra)
        result = subprocess.run([sys.executable, HELPER, self.folder], text=True,
                                input=json.dumps(data), capture_output=True)
        response = json.loads(result.stdout)
        self.assertEqual(result.returncode == 0, response["ok"])
        return response

    def test_switch_and_restore(self):
        self.assertEqual(self.request("load")["text"], "")
        second = self.request("new", text="first")["name"]
        opened = self.request("open", second, "second", target="notes.md")
        self.assertEqual(opened["text"], "first")
        self.assertEqual(self.request("load")["name"], "notes.md")
        self.assertEqual((self.folder / second).read_text(), "second")

    def test_rename_collision(self):
        other = self.request("saveAs", text="draft", title="lecture")["name"]
        self.assertFalse(self.request("rename", text="different", title=other)["ok"])
        self.assertEqual((self.folder / other).read_text(), "draft")
        self.assertEqual(self.request("rename", text="new", title="week 1")["name"], "week 1.md")

    def test_recover_last_edit(self):
        result = self.request("delete", text="unsaved edits")
        self.assertEqual(result["text"], "")
        trashed, = (self.folder / ".trash").glob("*.md")
        self.assertEqual(trashed.read_text(), "unsaved edits")

    def test_reject_paths_and_symlinks(self):
        outside = self.folder.parent / "outside.md"
        outside.write_text("keep")
        self.folder.mkdir()
        (self.folder / "link.md").symlink_to(outside)
        for name in ("../outside.md", "link.md", ".hidden.md"):
            self.assertFalse(self.request("save", name, "replace")["ok"])
        self.assertEqual(outside.read_text(), "keep")

    def test_interrupted_replace(self):
        self.request("save", text="original")
        atomic = runpy.run_path(str(HELPER))["atomic"]
        path = self.folder / "notes.md"
        with patch("os.replace", side_effect=OSError), self.assertRaises(OSError):
            atomic(path, "incomplete")
        self.assertEqual(path.read_text(), "original")
        self.assertFalse(list(self.folder.glob(".notes.md*")))

    def test_long_note(self):
        text = "λ🌱\n" * 50000
        self.assertTrue(self.request("save", text=text)["ok"])
        self.assertEqual(self.request("load")["text"], text)


if __name__ == "__main__":
    unittest.main()
