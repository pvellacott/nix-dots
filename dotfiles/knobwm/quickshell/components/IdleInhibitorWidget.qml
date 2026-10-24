import Quickshell.Io
import QtQuick
import qs.services
import "Style.js" as Style

Item {
    id: root

    property real iconSize: 16
    property bool revealed: false
    readonly property bool active: inhibitorProcess.running
    readonly property bool hovered: mouseArea.containsMouse

    implicitWidth: coffeeIcon.implicitWidth
    implicitHeight: coffeeIcon.implicitHeight
    opacity: revealed || active ? 1 : 0
    scale: revealed || active ? 1 : 0.7

    Behavior on opacity { NumberAnimation { duration: 120 } }
    Behavior on scale { NumberAnimation { duration: 120 } }

    Process {
        id: inhibitorProcess
        command: [
            "systemd-inhibit",
            "--what=idle:sleep",
            "--who=quickshell",
            "--why=Coffee mode is enabled",
            "--mode=block",
            "sleep",
            "infinity"
        ]
    }

    Text {
        id: coffeeIcon

        anchors.centerIn: parent
        text: "󰅶"
        color: root.active ? SettingsService.barIcon : SettingsService.barMuted
        font.family: Style.monoFont
        font.pixelSize: root.iconSize
    }

    MouseArea {
        id: mouseArea

        anchors.fill: parent
        anchors.margins: -4
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: inhibitorProcess.running = !inhibitorProcess.running
    }
}
