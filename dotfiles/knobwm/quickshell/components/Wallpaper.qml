import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import "Style.js" as Style

Scope {
    id: root

    property string wallpaperPath: "/home/smoo/Pictures/Wallpapers/moutain6.png"

    FileView {
        id: wallpaperState
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/wallpaper/current"
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            var selected = String(text()).trim()
            if (selected) root.wallpaperPath = selected
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: wallpaperWindow

            required property var modelData
            property bool firstWallpaperActive: true
            property string displayedWallpaper: ""
            property string pendingWallpaper: ""
            property string transitionWallpaper: ""

            function wallpaperUrl(path) {
                return path ? "file://" + path : ""
            }

            function prepareWallpaper() {
                if (wallpaperFade.running || pendingWallpaper === displayedWallpaper) return

                transitionWallpaper = pendingWallpaper
                var incoming = firstWallpaperActive ? wallpaperB : wallpaperA
                incoming.opacity = 0
                incoming.source = wallpaperUrl(transitionWallpaper)
                if (incoming.status === Image.Ready) wallpaperFade.restart()
            }

            function finishWallpaperTransition() {
                if (firstWallpaperActive) wallpaperA.source = ""
                else wallpaperB.source = ""

                firstWallpaperActive = !firstWallpaperActive
                displayedWallpaper = transitionWallpaper
                if (pendingWallpaper !== displayedWallpaper) prepareWallpaper()
            }

            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            color: Style.background
            Component.onCompleted: {
                displayedWallpaper = root.wallpaperPath
                pendingWallpaper = root.wallpaperPath
                wallpaperA.source = wallpaperUrl(displayedWallpaper)
            }

            WlrLayershell.namespace: "wallpaper"
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            exclusionMode: ExclusionMode.Ignore

            Connections {
                target: root
                function onWallpaperPathChanged() {
                    wallpaperWindow.pendingWallpaper = root.wallpaperPath
                    wallpaperWindow.prepareWallpaper()
                }
            }

            Image {
                id: wallpaperA
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: true
                onStatusChanged: {
                    if (status === Image.Ready && !wallpaperWindow.firstWallpaperActive)
                        wallpaperFade.restart()
                }
            }

            Image {
                id: wallpaperB
                anchors.fill: parent
                opacity: 0
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: true
                onStatusChanged: {
                    if (status === Image.Ready && wallpaperWindow.firstWallpaperActive)
                        wallpaperFade.restart()
                }
            }

            ParallelAnimation {
                id: wallpaperFade

                NumberAnimation {
                    target: wallpaperWindow.firstWallpaperActive ? wallpaperA : wallpaperB
                    property: "opacity"
                    to: 0
                    duration: 450
                    easing.type: Easing.InOutQuad
                }
                NumberAnimation {
                    target: wallpaperWindow.firstWallpaperActive ? wallpaperB : wallpaperA
                    property: "opacity"
                    to: 1
                    duration: 450
                    easing.type: Easing.InOutQuad
                }
                onFinished: wallpaperWindow.finishWallpaperTransition()
            }
        }
    }
}
