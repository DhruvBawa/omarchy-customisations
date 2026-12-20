#!/usr/bin/env bash
# Load only the display component, with a private runtime and synthetic data.
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
mkdir "$work/Commons" "$work/bin"
cp build/dhruv.lock/{LockStatus.qml,Status.js} "$work/"
cd "$work"
cat > Commons/Style.qml <<'QML'
pragma Singleton
import QtQuick
QtObject {
  readonly property var font: ({ family: "monospace", heading: 16, body: 12, bodySmall: 11, display: 24 })
}
QML
cat > Commons/Color.qml <<'QML'
pragma Singleton
import QtQuick
QtObject {
  readonly property var lock: ({ text: "white", placeholder: "gray" })
  readonly property color urgent: "red"
}
QML
cat > bin/omarchy-network-status <<'SH'
#!/bin/sh
printf 'wifi\tExample\t76\t5000\n'
SH
cat > bin/calcurse <<'SH'
#!/bin/sh
printf 'to do:\n1\tExample task\n2\tAnother task\n'
SH
chmod +x bin/*
cat > shell.qml <<'QML'
import QtQuick
import Quickshell
ShellRoot {
  LockStatus {
    id: display
    width: 1440
    height: 900
    fieldWidth: 410
    fieldTop: 505
    fieldBottom: 565
    fingerprintConfigured: true
    fingerprintUnavailable: false
    running: true
  }
  Timer {
    interval: 800
    running: true
    onTriggered: {
      var details = Quickshell.env("DETAILS") === "true"
      if (display.networkName === (details ? "Example" : "Wi-Fi")
          && display.networkStrength === 76 && display.hasTodoData === details
          && display.todoItems.length === (details ? 2 : 0))
        console.log("DISPLAY_PASS")
      Qt.quit()
    }
  }
}
QML
for details in false true; do
    if [[ $details == true ]]; then
        sed -i 's/showPersonalDetails: false/showPersonalDetails: true/' LockStatus.qml
    fi
    env -i HOME="$work" XDG_RUNTIME_DIR="$work" PATH="$work/bin:/usr/bin" \
        QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software DETAILS="$details" USER=Example \
        timeout 6 qs -p "$work/shell.qml" > log 2>&1 || { cat log; exit 1; }
    if grep -E "(LockStatus.qml|Status.js):[0-9]+|ReferenceError|TypeError" log; then exit 1; fi
    grep -q DISPLAY_PASS log || { cat log; exit 1; }
    echo "Display passed (personal details: $details)"
done
