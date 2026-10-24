pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Workspace state from knobwm's IPC socket, one JSON line per change.
Singleton {
    id: root

    property int workspace: 1
    property var occupied: []
    property bool fullscreen: false

    property Socket socket: null

    function switchTo(target) {
        if (!socket || !socket.connected) return
        socket.write("workspace " + target + "\n")
        socket.flush()
    }

    function connect() {
        if (socket) socket.destroy()
        socket = socketComponent.createObject(root)
    }

    function applyStatus(line) {
        let status
        try {
            status = JSON.parse(line)
        } catch (e) {
            return
        }
        workspace = status.workspace
        occupied = status.occupied
        fullscreen = status.fullscreen
    }

    Component {
        id: socketComponent

        Socket {
            path: Quickshell.env("XDG_RUNTIME_DIR") + "/knobwm-" + Quickshell.env("WAYLAND_DISPLAY") + ".sock"
            connected: true
            parser: SplitParser {
                onRead: line => root.applyStatus(line)
            }
        }
    }

    // A Socket that failed to connect stays failed, and knobwm may start
    // after the bar or restart under it, so retry with a fresh one.
    Timer {
        interval: 1000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: if (!root.socket || !root.socket.connected) root.connect()
    }
}
