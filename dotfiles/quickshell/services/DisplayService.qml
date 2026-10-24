pragma Singleton

import Quickshell
import Quickshell.Io

// Laptops set their backlight with brightnessctl. Machines without one, like
// the desktop's DisplayPort monitor, set the monitor's own brightness over
// DDC/CI with ddcutil (VCP feature 10), which takes about half a second.
Singleton {
    id: root

    property real brightness: 50
    // A change made while ddcutil is still busy is sent once it finishes.
    property bool pendingSet: false

    readonly property string backlightTest: "ls /sys/class/backlight/* >/dev/null 2>&1"

    function refresh() {
        if (!readBrightness.running) readBrightness.running = true
    }

    function setBrightness(value) {
        brightness = value
        if (setBrightnessProcess.running)
            pendingSet = true
        else
            setBrightnessProcess.running = true
    }

    Process {
        id: readBrightness
        command: ["bash", "-c",
            "if " + root.backlightTest + "; then brightnessctl -c backlight -m | cut -d, -f4 | tr -d '%'; "
            + "else ddcutil getvcp 10 --brief | awk '{ print int($4 * 100 / $5) }'; fi"]
        stdout: StdioCollector {
            onStreamFinished: {
                var value = Number(String(text).trim())
                if (!isNaN(value) && value > 0) root.brightness = value
            }
        }
    }

    Process {
        id: setBrightnessProcess
        command: ["bash", "-c",
            "if " + root.backlightTest + "; then brightnessctl -c backlight -e4 -n2 set \"$1%\"; "
            + "else ddcutil setvcp 10 \"$1\" --noverify; fi",
            "bash", String(Math.round(root.brightness))]
        onExited: {
            if (root.pendingSet) {
                root.pendingSet = false
                running = true
            }
        }
    }
}
