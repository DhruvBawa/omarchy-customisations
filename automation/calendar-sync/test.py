"""Exercise the adapter with a disposable home and a fake Google Workspace CLI."""
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

ADAPTER = Path(__file__).resolve().with_name("omarchy-calendar-gws")
PLUGIN = Path.home() / ".config/omarchy/plugins/tmn73.calendar/sync"


class CalendarTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.home = Path(temp.name)
        self.env = dict(HOME=temp.name, PATH=f"{temp.name}:/usr/bin")
        self.source = self.home / ".config/calcurse/caldav/oauth2_cred"
        self.source.parent.mkdir(parents=True)
        self.sample = dict(client_id="example", client_secret="dummy", refresh_token="sample")
        self.source.write_text(json.dumps(dict(self.sample, extra="omit")))
        self.profile = self.home / ".config/gws-calcurse-calendar"
        self.dest = self.profile / "credentials.json"
        self.cache = self.profile / "token_cache.json"
        fake = self.home / "gws"
        fake.write_text("""#!/usr/bin/python3
import json, os, sys
from pathlib import Path
assert os.environ["GOOGLE_WORKSPACE_CLI_CONFIG_DIR"] == str(Path.home() / ".config/gws-calcurse-calendar")
if sys.argv[1:] == ["--version"]:
    print("gws 0.13.2")
elif sys.argv[1:] == ["calendar", "calendarList", "list"]:
    print(json.dumps({"items": [{"id": "test", "summary": "Sample"}]}))
else:
    print(json.dumps(sys.argv[1:]))
""")
        fake.chmod(0o700)

    def call(self, *args, status=0):
        result = subprocess.run([ADAPTER, *args], env=self.env, text=True,
                                capture_output=True, timeout=5)
        self.assertEqual(result.returncode, status, result.stderr)
        return result

    def test_private_profile_and_arguments(self):
        args = ["calendar", "events", "list", "--params", '{"q":"two words"}']
        self.assertEqual(json.loads(self.call(*args).stdout), args)
        self.assertEqual(json.loads(self.dest.read_text()), dict(self.sample, type="authorized_user"))
        self.assertEqual(self.profile.stat().st_mode & 0o777, 0o700)
        self.assertEqual(self.dest.stat().st_mode & 0o777, 0o600)

    def test_cache_only_invalidated_on_change(self):
        self.call("--version")
        self.cache.write_text("existing")
        original = self.dest.stat().st_ino
        self.call("--version")
        self.assertEqual(original, self.dest.stat().st_ino)
        self.assertTrue(self.cache.exists())
        self.source.write_text(json.dumps(dict(self.sample, refresh_token="changed")))
        self.call("--version")
        self.assertFalse(self.cache.exists())
        self.assertEqual(json.loads(self.dest.read_text())["refresh_token"], "changed")

    def test_bad_input_preserves_profile(self):
        self.call("--version")
        previous = self.dest.read_bytes()
        for bad in ["broken", "[]", '{"client_secret":"dummy"}']:
            self.source.write_text(bad)
            result = self.call("--version", status=1)
            self.assertEqual(result.stdout, "")
            self.assertNotIn("dummy", result.stderr)
            self.assertEqual(self.dest.read_bytes(), previous)

    def test_missing_login(self):
        self.source.unlink()
        self.call("--version", status=1)
        self.assertFalse(self.dest.exists())

    def test_refuses_symlink_profile(self):
        self.profile.symlink_to(self.home)
        self.call("--version", status=1)
        self.assertFalse((self.home / "credentials.json").exists())

    def test_write_contract(self):
        data = self.call("auth", "export", "--unmasked").stdout
        self.assertEqual(json.loads(data), dict(self.sample, type="authorized_user"))
        self.call("auth", "login", status=1)

    @unittest.skipUnless((PLUGIN / "omarchy_calendar_sync/gws.py").exists(), "plugin unavailable")
    def test_plugin_integration(self):
        sys.path.insert(0, str(PLUGIN))
        self.addCleanup(sys.path.pop, 0)
        sys.dont_write_bytecode = True
        from omarchy_calendar_sync.gws import Gws

        def runner(argv, env):
            result = self.call(*argv[1:])
            return result.returncode, result.stdout, result.stderr

        def fake_http(*args):
            return 200, '{"access_token": "synthetic"}'

        client = Gws(self.profile, runner=runner, binary=str(ADAPTER), http=fake_http)
        client.check()
        self.assertEqual(client.calendars()[0]["name"], "Sample")
        self.assertEqual(client._token(), "synthetic")


if __name__ == "__main__":
    unittest.main()
