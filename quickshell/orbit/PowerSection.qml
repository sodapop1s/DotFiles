import QtQuick
import Quickshell.Io

// Restart and power off, as icons in the panel's corner. The first click arms a button (it grows to ask) and the
// second one, within 4 seconds, runs it.
Row {
    id: root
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

    component PowerButton: Rectangle {
        id: btn
        property string action
        property int icon
        property string ask
        readonly property bool hot: root.armed === action
        width: hot ? askText.implicitWidth + 24 : 32
        height: 32; radius: 16
        color: hot ? Theme.crit : area.containsMouse ? Theme.hairline : Theme.raised
        Behavior on width { NumberAnimation { duration: 120 } }
        Icon { visible: !btn.hot; anchors.centerIn: parent; code: btn.icon; size: 17 }
        Text { id: askText; visible: btn.hot; anchors.centerIn: parent; text: btn.ask; color: Theme.bg; font { family: Theme.fontUi; pixelSize: 12; weight: Font.DemiBold } }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: root.press(btn.action) }
    }
    PowerButton { action: "reboot"; icon: 0xF0709; ask: "Restart?" }
    PowerButton { action: "poweroff"; icon: 0xF0425; ask: "Power off?" }
}
