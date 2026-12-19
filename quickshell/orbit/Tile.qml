import QtQuick
import QtQuick.Layouts

// A square-ish on/off button: icon, name, one line of state. Filled while on. With `more`, the corner arrow
// opens details (moreClicked) instead of switching.
Rectangle {
    id: tile
    property int icon: 0
    property string label: ""
    property string sub: ""
    property bool on: false
    property bool more: false
    signal clicked()
    signal moreClicked()

    readonly property color ink: on ? Theme.bg : Theme.text
    Layout.fillWidth: true
    Layout.preferredWidth: 1             // equal columns
    implicitHeight: 84
    radius: Theme.radius
    color: on ? (area.containsMouse ? Qt.lighter(Theme.accent, 1.08) : Theme.accent) : (area.containsMouse ? Theme.hairline : Theme.raised)
    Behavior on color { ColorAnimation { duration: 120 } }

    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: tile.clicked() }

    Icon { x: 14; y: 12; code: tile.icon; size: 20; color: tile.ink }
    Column {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 14; rightMargin: 10; bottomMargin: 11 }
        spacing: 1
        Text { width: parent.width; text: tile.label; color: tile.ink; elide: Text.ElideRight; font { family: Theme.fontUi; pixelSize: Theme.sizeUi; weight: Font.DemiBold } }
        Text { width: parent.width; text: tile.sub; color: tile.on ? Qt.alpha(Theme.bg, 0.75) : Theme.muted; elide: Text.ElideRight; textFormat: Text.PlainText; font { family: Theme.fontUi; pixelSize: 11 } }
    }
    Rectangle {
        visible: tile.more
        anchors { right: parent.right; top: parent.top; margins: 8 }
        width: 26; height: 26; radius: 13
        color: moreArea.containsMouse ? Qt.alpha(tile.ink, 0.16) : "transparent"
        Icon { anchors.centerIn: parent; code: 0xF0142; size: 18; color: tile.ink }
        MouseArea { id: moreArea; anchors.fill: parent; hoverEnabled: true; onClicked: tile.moreClicked() }
    }
}
