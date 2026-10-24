import Quickshell
import Quickshell.Wayland
import QtQuick

// Closes a popup when anything outside it is clicked. Stands in for
// HyprlandFocusGrab, which only exists on Hyprland. It covers the screen just
// below the popup's Overlay layer, so the click that dismisses is swallowed.
PanelWindow {
    id: root

    required property var shellScreen
    property bool active: false

    signal cleared()

    screen: shellScreen
    visible: active
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.namespace: "popup-dismiss"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: root.cleared()
    }
}
