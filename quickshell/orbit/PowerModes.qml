import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower

// Battery saver / balanced / performance, as one row. power-profiles-daemon pushes changes, so nothing is polled.
Rectangle {
    id: root
    Layout.fillWidth: true
    implicitHeight: 38
    radius: Theme.radius
    color: Theme.raised

    readonly property var modes: [
        { profile: PowerProfile.PowerSaver, label: "Saver", icon: 0xF032A },
        { profile: PowerProfile.Balanced, label: "Balanced", icon: 0xF05D1 },
        { profile: PowerProfile.Performance, label: "Performance", icon: 0xF04C5 }
    ].filter(m => m.profile !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile)

    Row {
        anchors { fill: parent; margins: 4 }
        Repeater {
            model: root.modes
            delegate: Rectangle {
                id: seg
                required property var modelData
                readonly property bool on: PowerProfiles.profile === modelData.profile
                readonly property color ink: on ? Theme.bg : area.containsMouse ? Theme.text : Theme.muted
                width: parent.width / root.modes.length; height: parent.height
                radius: Theme.radius - 4
                color: on ? Theme.text : "transparent"
                Row {
                    anchors.centerIn: parent
                    spacing: 6
                    Icon { anchors.verticalCenter: parent.verticalCenter; code: seg.modelData.icon; size: 15; color: seg.ink }
                    Text { anchors.verticalCenter: parent.verticalCenter; text: seg.modelData.label; color: seg.ink; font { family: Theme.fontUi; pixelSize: 12 } }
                }
                MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: PowerProfiles.profile = seg.modelData.profile }
            }
        }
    }
}
