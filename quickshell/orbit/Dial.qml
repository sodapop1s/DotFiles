import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes

// A small ring gauge with its value in the middle and a name below. Colour is only for state.
ColumnLayout {
    id: dial
    property string label: ""
    property string value: "—"
    property real fraction: 0
    property color tone: Theme.text

    Layout.fillWidth: true
    Layout.preferredWidth: 1
    spacing: 7

    Item {
        Layout.alignment: Qt.AlignHCenter
        implicitWidth: 62; implicitHeight: 62
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeWidth: 5; strokeColor: Theme.raised; fillColor: "transparent"
                PathAngleArc { centerX: 31; centerY: 31; radiusX: 28; radiusY: 28; startAngle: 0; sweepAngle: 360 }
            }
            ShapePath {
                strokeWidth: 5; strokeColor: dial.tone; fillColor: "transparent"; capStyle: ShapePath.RoundCap
                PathAngleArc { centerX: 31; centerY: 31; radiusX: 28; radiusY: 28; startAngle: -90; sweepAngle: 360 * Math.max(0.005, Math.min(1, dial.fraction)) }
            }
        }
        Text { anchors.centerIn: parent; text: dial.value; color: Theme.text; font { family: Theme.fontUi; pixelSize: 13 } }
    }
    Text { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; text: dial.label; color: Theme.muted; font { family: Theme.fontUi; pixelSize: 11 } }
}
