import QtQuick
import Quickshell

ShellRoot {
  id: root
  property int step: 0
  Store {
    id: store
    dir: Quickshell.env("NOTES_TEST_DIR")
    onSavingChanged: {
      if (saving || !notesLoaded || error) return
      Qt.callLater(function() {
        if (root.step === 0) {
          root.step++
          store.setText("first note")
          store.flush()
          store.setText("continued typing")
        } else if (!store.dirty && root.step === 1) {
          root.step++
          store.newNote()
        } else if (root.step === 2) {
          root.step++
          store.openNote("notes.md")
        } else if (root.step === 3 && store.text === "continued typing") {
          console.log("STORE_CHECK_PASSED")
          Qt.quit()
        }
      })
    }
    onErrorChanged: if (error) console.error(error)
  }
  Timer { interval: 5000; running: true; onTriggered: Qt.quit() }
}
