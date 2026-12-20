"""Test the packaged helper without sending any traffic."""
from pathlib import Path
import subprocess
import tempfile
import unittest

HELPER = Path(__file__).resolve().parent / "build/dhruv.network/network-status"
EMPTY = "iface\twlan0\nrouter_ping_ms\t2.1\ninternet_ping_ms\t\n"


class NetworkStatusTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.directory = Path(temp.name)
        self.stub("stock", 'printf "%s" "$STATUS"; exit "$RESULT"')
        self.stub("ping", 'echo "$*" >> ping.log; echo "$PING"')
        self.stub("curl", """
            echo "$*" >> curl.log
            case "${!#}" in
                *gstatic.com/*) value=$FIRST ;;
                *1.1.1.1/*) value=$SECOND ;;
                *) exit 2 ;;
            esac
            [[ -n $value ]] || exit 1
            printf '%s' "$value"
        """)

    def stub(self, name, body):
        path = self.directory / name
        path.write_text("#!/bin/bash\n" + body + "\n")
        path.chmod(0o700)

    def check(self, expected, *args, status=EMPTY, result=0, **values):
        env = dict(PATH=f"{self.directory}:/usr/bin:/bin", TMPDIR=str(self.directory),
                   OMARCHY_STOCK_STATUS=str(self.directory / "stock"),
                   STATUS=status, RESULT=str(result), **values)
        proc = subprocess.run([HELPER, *args], cwd=self.directory, env=env,
                              capture_output=True, text=True, timeout=5)
        self.assertEqual(proc.returncode, result, proc.stderr)
        self.assertEqual(proc.stdout, expected)
        self.assertFalse(list(self.directory.glob("tmp.*")))

    def test_plain_status_skips_probes(self):
        self.check("wifi\n", status="wifi\n")
        self.assertFalse((self.directory / "ping.log").exists())
        self.assertFalse((self.directory / "curl.log").exists())

    def test_stock_wins(self):
        stock = EMPTY.rstrip("\n") + "11.7\n"
        self.check(stock, "--verbose", status=stock, PING="time=2 ms")
        self.assertFalse((self.directory / "curl.log").exists())

    def test_alternate_ping(self):
        self.check(EMPTY[:-1] + "7.4\n", "--verbose", PING="64 bytes: time=7.4 ms")
        self.assertIn("8.8.8.8", (self.directory / "ping.log").read_text())
        self.assertFalse((self.directory / "curl.log").exists())

    def test_tcp_milliseconds(self):
        self.check(EMPTY[:-1] + "13.25\n", "--verbose", FIRST="0.013250")
        self.assertEqual(len((self.directory / "curl.log").read_text().splitlines()), 1)

    def test_second_endpoint(self):
        self.check(EMPTY[:-1] + "21.00\n", "--verbose", SECOND="0.021")
        self.assertEqual(len((self.directory / "curl.log").read_text().splitlines()), 2)

    def test_all_probes_fail(self):
        self.check(EMPTY, "--verbose")

    def test_missing_field_stays_missing(self):
        self.check("iface\teth0\n", "--verbose", status="iface\teth0\n", PING="time=1 ms")
        self.assertFalse((self.directory / "curl.log").exists())

    def test_stock_failure_is_preserved(self):
        self.check(EMPTY, "--verbose", result=3, PING="time=5 ms")
        self.assertFalse((self.directory / "curl.log").exists())


if __name__ == "__main__":
    unittest.main()
