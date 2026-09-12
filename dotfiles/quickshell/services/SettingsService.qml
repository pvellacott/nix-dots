pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import "../components/Style.js" as Style

Singleton {
    readonly property real textSize: settings.textSize
    readonly property bool lightBar: settings.lightBar
    readonly property color barIcon: lightBar ? Style.barTextOnLight : Style.barTextOnDark
    readonly property color barMuted: lightBar ? Style.barMutedOnLight : Style.barMutedOnDark

    function toggleBarColors() {
        settings.lightBar = !settings.lightBar
    }

    function setTextSize(value) {
        settings.textSize = value
    }

    FileView {
        id: settingsFile

        path: Quickshell.statePath("settings.json")
        printErrors: false
        onAdapterUpdated: writeAdapter()
        onLoadFailed: writeAdapter()

        JsonAdapter {
            id: settings
            property real textSize: 14
            // Use dark text for light wallpapers by default.
            property bool lightBar: true
        }
    }
}
