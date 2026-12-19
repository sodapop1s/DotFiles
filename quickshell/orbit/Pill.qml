import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Wayland

// The default view: a small notch on the screen edge. Workspace dots, time, and network / sound / battery icons.
// Words appear only while something needs attention (no network, a running study timer).
PanelWindow {
    id: pill

    required property var host     // the shell root: the study timer lives on host.studyFocus

    // top or bottom, normally reserving its own strip so windows start past it (see Sys.setPill)
    readonly property bool atTop: Sys.pillPosition === "top"
    readonly property int ear: 12      // the curve that joins the notch to the screen edge
    readonly property int bend: 16     // its outer corners
    anchors.top: atTop
    anchors.bottom: !atTop
    implicitWidth: row.implicitWidth + 2 * (ear + 20)
    implicitHeight: 34
    exclusiveZone: Sys.pillReserve ? implicitHeight : 0
    color: "transparent"
    WlrLayershell.namespace: "orbit-pill"

    SystemClock { id: clock; precision: SystemClock.Minutes }

    readonly property color batTone: Sys.charging ? Theme.good : Sys.batLevel <= 10 ? Theme.crit : Sys.batLevel <= 20 ? Theme.warn : Theme.text
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var audio: sink ? sink.audio : null
    PwObjectTracker { objects: [pill.sink].filter(n => n) }

    component Label: Text {
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.text
        font { family: Theme.fontUi; pixelSize: Theme.sizeUi }
    }
    component StatusDot: Rectangle { width: 8; height: 8; radius: 4; anchors.verticalCenter: parent.verticalCenter }

    Shape {
        id: shape
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        transform: Scale { origin.y: shape.height / 2; yScale: pill.atTop ? 1 : -1 }      // flipped at the bottom
        ShapePath {
            id: path
            readonly property real w: shape.width
            readonly property real h: shape.height
            readonly property real e: pill.ear
            readonly property real b: pill.bend
            strokeWidth: -1
            fillColor: Theme.panel
            startX: 0; startY: 0
            PathLine { x: path.w; y: 0 }
            PathQuad { x: path.w - path.e; y: path.e; controlX: path.w - path.e; controlY: 0 }
            PathLine { x: path.w - path.e; y: path.h - path.b }
            PathArc { x: path.w - path.e - path.b; y: path.h; radiusX: path.b; radiusY: path.b }
            PathLine { x: path.e + path.b; y: path.h }
            PathArc { x: path.e; y: path.h - path.b; radiusX: path.b; radiusY: path.b }
            PathLine { x: path.e; y: path.e }
            PathQuad { x: 0; y: 0; controlX: path.e; controlY: 0 }
        }
    }

    Row {
        id: row
        anchors.centerIn: parent
        height: parent.height
        spacing: 20

        Row {
            height: parent.height
            spacing: 6
            Repeater {
                model: Sys.workspaceList
                delegate: Item {
                    id: dot
                    required property var modelData
                    readonly property bool active: modelData.is_active
                    width: 8 + 14 * Math.max(0, dotSpring.value)
                    height: parent.height
                    Spring { id: dotSpring; target: dot.active ? 1 : 0 }
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width; height: 8; radius: 4
                        color: dot.active ? Theme.accent : dot.modelData.active_window_id !== null ? Theme.muted : Theme.hairline
                    }
                    MouseArea { anchors.fill: parent; onClicked: Sys.focusWorkspace(dot.modelData.idx) }
                }
            }
        }

        Label { text: Qt.formatDateTime(clock.date, "h:mm AP") }

        // appears only while the study timer is running or paused
        Row {
            readonly property var fs: pill.host.studyFocus
            visible: fs.phase !== "idle"
            height: parent.height
            spacing: 8
            StatusDot { color: parent.fs.running ? Theme.good : Theme.muted }
            Label {
                readonly property var fs: parent.fs
                text: (fs.phase === "focus" ? "Focus " : fs.phase === "break" ? "Break " : "Long break ") + fs.clock(fs.remaining) + (fs.running ? "" : " (paused)")
            }
        }

        Row {
            height: parent.height
            spacing: 12
            Row {
                height: parent.height
                spacing: 6
                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    size: 16
                    code: Sys.netState === "none" ? 0xF092D : Sys.netState === "limited" ? 0xF092B : Sys.wired ? 0xF0200 : 0xF0928
                    color: Sys.netState === "none" ? Theme.crit : Sys.netState === "limited" ? Theme.warn : Theme.text
                }
                Label { visible: Sys.netState !== "connected"; text: Sys.netState === "none" ? "No network" : "Limited network" }
            }
            Icon {
                anchors.verticalCenter: parent.verticalCenter
                visible: pill.audio !== null
                size: 16
                readonly property bool off: pill.audio !== null && (pill.audio.muted || pill.audio.volume <= 0)
                code: off ? 0xF0581 : pill.audio && pill.audio.volume < 0.5 ? 0xF0580 : 0xF057E
                color: off ? Theme.muted : Theme.text
            }
            Row {
                height: parent.height
                spacing: 7
                Shape {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 16; height: 16
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeWidth: 3; strokeColor: Theme.hairline; fillColor: "transparent"
                        PathAngleArc { centerX: 8; centerY: 8; radiusX: 6.5; radiusY: 6.5; startAngle: 0; sweepAngle: 360 }
                    }
                    ShapePath {
                        strokeWidth: 3; strokeColor: pill.batTone; fillColor: "transparent"; capStyle: ShapePath.RoundCap
                        PathAngleArc { centerX: 8; centerY: 8; radiusX: 6.5; radiusY: 6.5; startAngle: -90; sweepAngle: 3.6 * Math.max(1, Math.min(100, Sys.batLevel)) }
                    }
                }
                Label { text: Sys.batLevel + "%"; color: pill.batTone }
            }
        }
    }
}
