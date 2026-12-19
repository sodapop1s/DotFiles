import QtQuick
import QtQuick.Layouts

// A thick slider with its icon inside, 0..1. Emits moved(v) while dragging; clicking the icon emits iconClicked.
Rectangle {
    id: root
    property int icon: 0
    property real value: 0
    property bool dimmed: false          // muted
    signal moved(real v)
    signal iconClicked()

    readonly property real frac: Math.max(0, Math.min(1, value))
    Layout.fillWidth: true
    implicitHeight: 38
    radius: Theme.radius
    color: Theme.raised

    Rectangle {
        width: root.height + (root.width - root.height) * root.frac      // the icon always sits on the fill
        height: parent.height; radius: parent.radius
        color: root.dimmed ? Theme.hairline : Theme.text
    }
    Text {
        anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
        text: Math.round(root.value * 100) + "%"
        color: root.frac > 0.82 && !root.dimmed ? Theme.bg : Theme.muted
        font { family: Theme.fontUi; pixelSize: 12 }
    }
    MouseArea {
        anchors.fill: parent
        preventStealing: true            // dragging must not scroll the panel
        function set(mx) { root.moved(Math.max(0, Math.min(1, (mx - root.height) / (root.width - root.height)))) }
        onPressed: m => set(m.x)
        onPositionChanged: m => set(m.x)
    }
    Item {
        width: root.height; height: root.height
        Icon { anchors.centerIn: parent; code: root.icon; size: 18; color: root.dimmed ? Theme.muted : Theme.bg }
        MouseArea { anchors.fill: parent; onClicked: root.iconClicked() }
    }
}
