import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import "components"
import "components/Style.js" as Style
import qs.services

// Workspace state comes from knobwm's IPC socket through KnobwmService.
ShellRoot {
    id: root

    readonly property real textSize: SettingsService.textSize
    property bool barVisibilityInverted: false

    IpcHandler {
        target: "bar"

        function toggle() {
            root.barVisibilityInverted = !root.barVisibilityInverted
        }

        function toggleColors() {
            SettingsService.toggleBarColors()
        }
    }

    Wallpaper {}
    Notifications {}

    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData
            readonly property bool automaticallyVisible: !KnobwmService.fullscreen
            readonly property var displayedWorkspaces: {
                const workspaces = [1, 2, 3, 4, 5]
                for (const workspace of KnobwmService.occupied.concat(KnobwmService.workspace)) {
                    if (!workspaces.includes(workspace))
                        workspaces.push(workspace)
                }
                return workspaces.sort((a, b) => a - b)
            }

            screen: modelData
            visible: root.barVisibilityInverted ? !automaticallyVisible : automaticallyVisible
            implicitHeight: 28
            anchors { top: true; left: true; right: true }
            margins.top: 3
            color: "transparent"

            WlrLayershell.namespace: "bar"
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            Row {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: 12
                spacing: 4

                Repeater {
                    model: displayedWorkspaces

                    Rectangle {
                        id: workspaceButton
                        required property int modelData

                        width: 18
                        height: 18
                        radius: 2
                        readonly property bool active: KnobwmService.workspace === modelData
                        readonly property bool occupied: KnobwmService.occupied.includes(modelData)

                        color: "transparent"
                        border.color: "transparent"
                        border.width: 0

                        Text {
                            anchors.centerIn: parent
                            text: parent.active ? "󰝥" : modelData
                            color: parent.occupied ? SettingsService.barIcon : SettingsService.barMuted
                            font.family: Style.monoFont
                            font.pixelSize: root.textSize
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: KnobwmService.switchTo(workspaceButton.modelData)
                        }
                    }
                }
            }

            DateTimeWidget {
                anchors.centerIn: parent
                textSize: root.textSize
            }

            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.rightMargin: 12
                spacing: 12

                NetworkWidget {
                    id: networkWidget
                    shellScreen: modelData
                    iconSize: root.textSize + 2
                    onOpened: {
                        audioWidget.closePopup()
                        displayWidget.closePopup()
                        bluetoothWidget.closePopup()
                        powerWidget.closePopup()
                    }
                }

                BluetoothWidget {
                    id: bluetoothWidget
                    shellScreen: modelData
                    iconSize: root.textSize + 2
                    onOpened: {
                        audioWidget.closePopup()
                        displayWidget.closePopup()
                        networkWidget.closePopup()
                        powerWidget.closePopup()
                    }
                }

                AudioWidget {
                    id: audioWidget
                    shellScreen: modelData
                    iconSize: root.textSize + 2
                    onOpened: {
                        displayWidget.closePopup()
                        networkWidget.closePopup()
                        bluetoothWidget.closePopup()
                        powerWidget.closePopup()
                    }
                }

                DisplayWidget {
                    id: displayWidget
                    shellScreen: modelData
                    iconSize: root.textSize + 2
                    onOpened: {
                        audioWidget.closePopup()
                        networkWidget.closePopup()
                        bluetoothWidget.closePopup()
                        powerWidget.closePopup()
                    }
                }

                BatteryWidget {
                    anchors.verticalCenter: parent.verticalCenter
                    textSize: root.textSize
                }

                PowerWidget {
                    id: powerWidget
                    shellScreen: modelData
                    iconSize: root.textSize + 2
                    onOpened: {
                        audioWidget.closePopup()
                        displayWidget.closePopup()
                        networkWidget.closePopup()
                        bluetoothWidget.closePopup()
                    }
                }
            }
        }
    }
}
