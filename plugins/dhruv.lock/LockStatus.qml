import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import qs.Commons
import qs.Commons as Commons
import "Status.js" as Status

Item {
  id: root
  required property bool running
  required property bool fingerprintConfigured
  required property bool fingerprintUnavailable
  required property real fieldWidth
  required property real fieldTop
  required property real fieldBottom

  // Anyone at the locked screen can read these details.
  readonly property bool showPersonalDetails: false
  readonly property int maxVisibleTodos: 6
  property var network: Status.network("", false)
  readonly property string networkKind: network.kind
  readonly property string networkName: network.name
  readonly property int networkStrength: network.strength
  property var todoItems: []
  property bool hasTodoData: false
  readonly property var batteryDevice: UPower.displayDevice
  readonly property bool batteryPresent: !!(batteryDevice && batteryDevice.isPresent)
  readonly property int batteryPercent: batteryPresent ? Math.round(batteryDevice.percentage * 100) : 0
  readonly property bool batteryCharging: batteryPresent && batteryDevice.state === UPowerDeviceState.Charging

  readonly property string networkIcon: {
    if (networkKind === "ethernet") return "󰈀"
    if (networkKind !== "wifi") return "󰤮"
    if (networkStrength >= 75) return "󰤨"
    if (networkStrength >= 50) return "󰤥"
    if (networkStrength >= 25) return "󰤢"
    return "󰤟"
  }

  readonly property string batteryIcon: {
    if (!batteryPresent) return ""
    if (batteryCharging) return "󰂄"
    if (batteryPercent >= 90) return "󰁹"
    if (batteryPercent >= 70) return "󰂁"
    if (batteryPercent >= 50) return "󰁿"
    if (batteryPercent >= 30) return "󰁽"
    if (batteryPercent >= 10) return "󰁻"
    return "󰂎"
  }

  SystemClock {
    id: clock
    precision: SystemClock.Minutes
  }

  Timer {
    interval: 10000
    running: root.running
    triggeredOnStart: true
    repeat: true
    onTriggered: if (!networkProc.running) networkProc.running = true
  }

  Process {
    id: networkProc
    command: ["omarchy-network-status"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.network = Status.network(text, root.showPersonalDetails)
    }
  }

  Timer {
    interval: 60000
    running: root.running && root.showPersonalDetails && root.width >= 1100
    triggeredOnStart: true
    repeat: true
    onTriggered: if (!todoProc.running) todoProc.running = true
  }

  Process {
    id: todoProc
    command: ["calcurse", "--read-only", "-t", "--format-todo", "%p\\t%m\\n"]
    stdout: StdioCollector { id: todoOutput; waitForEnd: true }
    onExited: function(code) {
      root.hasTodoData = code === 0
      root.todoItems = root.hasTodoData ? Status.tasks(todoOutput.text) : []
    }
  }

  Item {
    anchors.fill: parent
    Rectangle {
      id: todoPanel
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      anchors.rightMargin: Math.max(32, parent.width * 0.035)
      width: Math.min(390, parent.width * 0.27)
      height: todoColumn.implicitHeight + 40
      visible: root.showPersonalDetails && root.hasTodoData && parent.width >= 1100
               && x >= (parent.width + root.fieldWidth) / 2 + 16 && height <= parent.height - 160
      radius: 22
      color: Qt.rgba(0.05, 0.06, 0.07, 0.76)
      border.width: 1
      border.color: Qt.rgba(1, 1, 1, 0.16)

      Column {
        id: todoColumn
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 20
        spacing: 13

        Row {
          width: parent.width
          height: 28

          Text {
            width: parent.width - todoCount.width
            anchors.verticalCenter: parent.verticalCenter
            text: "󰄬  TO DO"
            color: Commons.Color.lock.text
            font.family: Style.font.family
            font.pixelSize: Math.max(14, Style.font.heading)
            font.weight: Font.DemiBold
            font.letterSpacing: 1
          }

          Text {
            id: todoCount
            anchors.verticalCenter: parent.verticalCenter
            text: root.todoItems.length
            color: Commons.Color.lock.placeholder
            font.family: Style.font.family
            font.pixelSize: Math.max(12, Style.font.body)
          }
        }

        Rectangle {
          width: parent.width
          height: 1
          color: Qt.rgba(1, 1, 1, 0.12)
        }

        Text {
          width: parent.width
          visible: root.todoItems.length === 0
          text: "All caught up"
          color: Commons.Color.lock.placeholder
          font.family: Style.font.family
          font.pixelSize: Math.max(13, Style.font.body)
          horizontalAlignment: Text.AlignHCenter
        }

        Repeater {
          model: root.todoItems.slice(0, root.maxVisibleTodos)

          delegate: Item {
            required property var modelData
            width: todoColumn.width
            height: Math.max(28, todoDescription.implicitHeight)

            Rectangle {
              id: priorityBadge
              anchors.left: parent.left
              anchors.verticalCenter: parent.verticalCenter
              width: 26
              height: 26
              radius: 8
              color: Qt.rgba(1, 1, 1, 0.09)

              Text {
                anchors.centerIn: parent
                text: modelData.priority
                color: Commons.Color.lock.text
                font.family: Style.font.family
                font.pixelSize: 12
                font.weight: Font.DemiBold
              }
            }

            Text {
              id: todoDescription
              anchors.left: priorityBadge.right
              anchors.right: parent.right
              anchors.leftMargin: 12
              anchors.verticalCenter: parent.verticalCenter
              textFormat: Text.PlainText
              text: modelData.description
              color: Qt.rgba(1, 1, 1, 0.84)
              font.family: Style.font.family
              font.pixelSize: Math.max(13, Style.font.body)
              wrapMode: Text.Wrap
              maximumLineCount: 2
              elide: Text.ElideRight
            }
          }
        }

        Text {
          width: parent.width
          visible: root.todoItems.length > root.maxVisibleTodos
          text: "+" + (root.todoItems.length - root.maxVisibleTodos) + " more in Calcurse"
          color: Commons.Color.lock.placeholder
          font.family: Style.font.family
          font.pixelSize: Math.max(11, Style.font.bodySmall)
          horizontalAlignment: Text.AlignHCenter
        }
      }
    }

    Row {
      visible: root.height >= 400
      anchors.bottom: parent.bottom
      anchors.horizontalCenter: parent.horizontalCenter
      anchors.bottomMargin: Math.max(30, parent.height * 0.045)
      spacing: 12

      Rectangle {
        width: Math.min(networkStatus.implicitWidth + 30, Math.max(90, root.width - 150))
        height: 38
        radius: 19
        color: Qt.rgba(0.05, 0.06, 0.07, 0.72)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.16)

        Text {
          id: networkStatus
          width: parent.width - 30
          textFormat: Text.PlainText
          elide: Text.ElideRight
          anchors.centerIn: parent
          text: root.networkIcon + "  " + root.networkName
          color: Commons.Color.lock.text
          font.family: Style.font.family
          font.pixelSize: Math.max(13, Style.font.body)
        }
      }

      Rectangle {
        visible: root.batteryPresent
        width: batteryStatus.implicitWidth + 30
        height: 38
        radius: 19
        color: Qt.rgba(0.05, 0.06, 0.07, 0.72)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.16)

        Text {
          id: batteryStatus
          anchors.centerIn: parent
          text: root.batteryIcon + "  " + root.batteryPercent + "%"
          color: root.batteryPercent <= 15 && !root.batteryCharging ? Commons.Color.urgent : Commons.Color.lock.text
          font.family: Style.font.family
          font.pixelSize: Math.max(13, Style.font.body)
        }
      }
    }

    Column {
      anchors.horizontalCenter: parent.horizontalCenter
      y: root.fieldTop - height - 18
      visible: y >= 8 && root.height >= 480
      width: Math.min(460, parent.width - 48)
      spacing: 10

      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.formatDateTime(clock.date, "HH:mm")
        color: Commons.Color.lock.text
        font.family: Style.font.family
        font.pixelSize: Math.max(68, Math.min(108, root.height * 0.12))
        font.weight: Font.Light
        style: Text.Raised
        styleColor: Qt.rgba(0, 0, 0, 0.35)
      }

      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.formatDateTime(clock.date, "dddd, d MMMM")
        color: Qt.rgba(1, 1, 1, 0.82)
        font.family: Style.font.family
        font.pixelSize: Math.max(16, Style.font.heading)
        font.letterSpacing: 0.5
      }

      Item { width: 1; height: 22 }

      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.showPersonalDetails ? Quickshell.env("USER") : ""
        visible: text.length > 0
        textFormat: Text.PlainText
        color: Commons.Color.lock.text
        font.family: Style.font.family
        font.pixelSize: Math.max(18, Style.font.display)
        font.weight: Font.Medium
      }

      Item { width: 1; height: 4 }

    }

    Text {
      anchors.horizontalCenter: parent.horizontalCenter
      y: root.fieldBottom + 12
      visible: !root.fingerprintUnavailable && root.height >= 480
      text: root.fingerprintConfigured ? "Enter your password or use your fingerprint" : "Enter your password to unlock"
      color: Qt.rgba(1, 1, 1, 0.68)
      font.family: Style.font.family
      font.pixelSize: Math.max(11, Style.font.bodySmall)
    }
  }
}
