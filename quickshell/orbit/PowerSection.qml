import QtQuick
import QtQuick.Layouts
import Quickshell.Io

// Restart and power off. The first click arms a button and the second one, within 4 seconds, runs it.
RowLayout {
    id: root
    Layout.fillWidth: true
    spacing: 8

    property bool active: false          // the panel is open; closing it disarms
    property string armed: ""            // "", "reboot" or "poweroff"
    onActiveChanged: armed = ""

    function press(action) {
        if (armed !== action) { armed = action; disarm.restart(); return }
        armed = ""
        proc.command = ["systemctl", action]
        proc.running = true
    }
    Timer { id: disarm; interval: 4000; onTriggered: root.armed = "" }
    Process { id: proc }

    Text {
        text: root.armed ? "Click again to confirm" : "Power"
        color: root.armed ? Theme.warn : Theme.muted
        Layout.fillWidth: true
        font { family: Theme.fontUi; pixelSize: Theme.sizeUi }
    }
    Chip { text: "Restart"; danger: true; selected: root.armed === "reboot"; onClicked: root.press("reboot") }
    Chip { text: "Power off"; danger: true; selected: root.armed === "poweroff"; onClicked: root.press("poweroff") }
}
