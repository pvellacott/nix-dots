import QtQuick
import QtQuick.Controls
import "Style.js" as Style

Slider {
    id: control

    implicitHeight: 20

    background: Rectangle {
        x: control.leftPadding
        y: control.topPadding + (control.availableHeight - height) / 2
        width: control.availableWidth
        height: 3
        radius: height / 2
        color: Style.inactiveBorder

        Rectangle {
            width: control.visualPosition * parent.width
            height: parent.height
            radius: parent.radius
            color: control.enabled ? Style.border : Style.dimForeground
        }
    }

    handle: Rectangle {
        x: control.leftPadding + control.visualPosition * (control.availableWidth - width)
        y: control.topPadding + (control.availableHeight - height) / 2
        implicitWidth: 10
        implicitHeight: 10
        radius: width / 2
        color: control.enabled ? Style.foreground : Style.dimForeground
    }
}
