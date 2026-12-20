"""Run the built daemon against a private D-Bus with a simulated BlueZ device."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile

import dbus
import dbus.service
from dbus.mainloop.glib import DBusGMainLoop
from gi.repository import GLib


class AdapterList(dbus.service.Object):
    @dbus.service.method("org.freedesktop.DBus.ObjectManager", out_signature="a{oa{sa{sv}}}")
    def GetManagedObjects(self):
        return {"/org/bluez/hci0": {"org.bluez.Adapter1": {}}}


class Buds(dbus.service.Object):
    polls = 0
    attempts = 0

    @dbus.service.method("org.freedesktop.DBus.Properties", in_signature="ss", out_signature="v")
    def Get(self, interface, name):
        if name == "Alias":
            return "Galaxy Buds"
        if name == "UUIDs":
            return dbus.Array([], signature="s")
        if name == "Connected":
            self.polls += 1
            # Disconnect between the initial wait and the control link check.
            return dbus.Boolean(self.polls == 2)
        raise dbus.exceptions.DBusException("Unknown property")

    @dbus.service.method("org.bluez.Device1")
    def Connect(self):
        self.attempts += 1


def run():
    DBusGMainLoop(set_as_default=True)
    bus = dbus.SessionBus()
    name = dbus.service.BusName("org.bluez", bus, do_not_queue=True)
    adapter = AdapterList(name, "/")
    buds = Buds(name, "/org/bluez/hci0/dev_02_00_00_00_00_01")
    loop = GLib.MainLoop()
    binary = Path(__file__).resolve().parent / "build/galaxybudsd"
    env = dict(os.environ, DBUS_SYSTEM_BUS_ADDRESS=os.environ["DBUS_SESSION_BUS_ADDRESS"],
               PATH=os.environ["HOME"], RUST_LOG="info")
    with subprocess.Popen([binary, "--passive", "--device", "02:00:00:00:00:01"],
                          env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True) as proc:
        def check():
            if buds.polls >= 4 or buds.attempts or proc.poll() is not None:
                loop.quit()
                return False
            return True

        GLib.timeout_add(100, check)
        GLib.timeout_add_seconds(12, loop.quit)
        try:
            loop.run()
        finally:
            proc.terminate()
            output, _ = proc.communicate(timeout=5)
    if buds.polls < 4 or buds.attempts or "disconnected before the SPP profile opened" not in output:
        sys.exit(f"Unexpected passive behaviour ({buds.polls} polls, {buds.attempts} attempts)\n{output}")
    print("PASS: waited, caught a disconnect and resumed waiting without calling Connect")


if __name__ == "__main__":
    if len(sys.argv) == 1:
        with tempfile.TemporaryDirectory() as home:
            subprocess.run(["dbus-run-session", "--", sys.executable, __file__, home],
                           env={"HOME": home, "XDG_RUNTIME_DIR": home, "PATH": os.defpath}, check=True)
    elif sys.argv[1] == os.environ["HOME"] and os.environ.get("DBUS_SESSION_BUS_ADDRESS"):
        run()
