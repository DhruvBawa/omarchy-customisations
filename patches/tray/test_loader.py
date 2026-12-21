"""Exercise Tray's actual Loader against a temporary widget, offscreen."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile

base = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).parent / "build"
tray = (base / "io.github.tyrichards.tray/Tray.qml").read_text()
start = tray.index("    Loader {\n      id: installedWidgetLoader")
loader = tray[start:tray.index("\n    }", start) + 6]

with tempfile.TemporaryDirectory() as tmp:
    directory = Path(tmp)
    (directory / "Widget.qml").write_text("import QtQuick\nItem { property int answer: 42 }\n")
    (directory / "tst_loader.qml").write_text("""
import QtQuick
import QtTest

TestCase {
    id: hostedRoot
    name: "TrayLoader"
    property var registryComponent: null
    property string customType: ""
    property string installedSourceDir: Qt.resolvedUrl(".").toString().slice(7, -1)
    property var installedManifest: null
    property int injected: 0
    function injectProps() { if (installedWidgetLoader.item) injected = installedWidgetLoader.item.answer }
""" + loader + """
    function test_fallback() {
        verify(!installedWidgetLoader.active)
        registryComponent = {}
        installedManifest = {entryPoints: {barWidget: "Widget.qml"}}
        verify(!installedWidgetLoader.active)
        customType = "command"
        registryComponent = null
        verify(!installedWidgetLoader.active)
        customType = ""
        tryCompare(installedWidgetLoader, "status", Loader.Ready)
        compare(injected, 42)
        installedManifest = null
        verify(!installedWidgetLoader.active)
    }
}
""")
    subprocess.run(["/usr/lib/qt6/bin/qmltestrunner", "-input", tmp], check=True,
                   env={**os.environ, "HOME": tmp, "XDG_RUNTIME_DIR": tmp,
                        "QT_QPA_PLATFORM": "offscreen"})
