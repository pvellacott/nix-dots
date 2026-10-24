import QtQuick
import qs.services

Rectangle {
    anchors.top: parent.bottom
    anchors.topMargin: 2
    anchors.horizontalCenter: parent.horizontalCenter
    width: 10
    height: 2
    radius: 1
    color: SettingsService.barIcon
}
