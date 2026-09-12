import QtQuick
import qs.services
import "Style.js" as Style

Item {
    id: root

    property real textSize: 13
    property bool showFullDate: false
    readonly property bool hovered: clockArea.containsMouse || idleInhibitor.hovered

    implicitWidth: clock.implicitWidth
    implicitHeight: clock.implicitHeight

    IdleInhibitorWidget {
        id: idleInhibitor

        anchors.right: clock.left
        anchors.rightMargin: 8
        anchors.verticalCenter: clock.verticalCenter
        iconSize: root.textSize + 2
        revealed: root.hovered
    }

    Text {
        id: clock

        anchors.centerIn: parent
        color: SettingsService.barIcon
        font.family: Style.monoFont
        font.pixelSize: root.textSize

        function updateTime() {
            text = Qt.formatDateTime(new Date(), root.showFullDate ? "dd/MM HH:mm" : "dddd HH:mm")
        }

        Component.onCompleted: updateTime()

        MouseArea {
            id: clockArea

            anchors.fill: parent
            anchors.margins: -4
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.showFullDate = !root.showFullDate
                clock.updateTime()
            }
        }

        Timer {
            interval: 1000
            running: true
            repeat: true
            onTriggered: clock.updateTime()
        }
    }
}
