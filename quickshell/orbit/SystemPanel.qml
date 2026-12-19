import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire

// Left panel: a small control centre. Tiles and sliders on top, four dials, and the rarely used things behind "More".
Flickable {
    id: flick
    anchors.fill: parent
    contentHeight: root.implicitHeight
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    property bool open: false
    property bool more: false
    onOpenChanged: if (!open) more = false
    signal manage(string tab)
    readonly property var s: Sys.stats
    readonly property var bat: s.battery || null
    readonly property var temps: s.temps || ({})
    readonly property var sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: [flick.sink].filter(n => n) }

    ColumnLayout {
    id: root
    width: flick.width
    spacing: 16

    function tone(v, warn, crit) { return v >= crit ? Theme.crit : v >= warn ? Theme.warn : Theme.text }
    function mins(m) { return m >= 60 ? Math.floor(m / 60) + " h " + (m % 60) + " min" : m + " min" }
    function degrees(v) { return v === undefined ? "—" : v + " °C" }
    readonly property string batteryLine: {
        if (!bat) return ""
        var out = [bat.status === "Not charging" ? "Charging is held at " + bat.pct + "%" : bat.status]
        if (bat.minutes !== null) out.push(mins(bat.minutes) + (bat.status === "Charging" ? " to full" : " left"))
        if (bat.watts > 0) out.push(bat.watts + " W")
        return out.join("  ·  ")
    }

    QuickSettings { spacing: 10; onManage: tab => flick.manage(tab) }
    WideSlider {
        readonly property var audio: flick.sink ? flick.sink.audio : null
        visible: audio !== null
        Layout.topMargin: -6
        icon: audio && audio.muted ? 0xF0581 : 0xF057E
        value: audio ? audio.volume : 0
        dimmed: audio !== null && audio.muted
        onMoved: v => { audio.volume = v; if (audio.muted) audio.muted = false }
        onIconClicked: audio.muted = !audio.muted
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: 4
        spacing: 0
        Dial { label: "Processor"; value: s.cpu === undefined ? "—" : s.cpu + "%"; fraction: (s.cpu || 0) / 100; tone: root.tone(s.cpu || 0, 80, 95) }
        Dial { label: "Memory"; value: s.mem === undefined ? "—" : s.mem + "%"; fraction: (s.mem || 0) / 100; tone: root.tone(s.mem || 0, 80, 92) }
        Dial { label: "Temperature"; value: temps.cpu === undefined ? "—" : temps.cpu + "°"; fraction: (temps.cpu || 0) / 100; tone: root.tone(temps.cpu || 0, 80, 90) }
        Dial {
            visible: bat !== null
            label: "Battery"
            value: bat ? bat.pct + "%" : "—"
            fraction: bat ? bat.pct / 100 : 0
            tone: !bat ? Theme.text : bat.status === "Charging" ? Theme.good : bat.pct <= 10 ? Theme.crit : bat.pct <= 20 ? Theme.warn : Theme.text
        }
    }

    // homelab services, only when some are listed in ~/.config/orbit/services.json
    Flow {
        visible: (s.services || []).length > 0
        Layout.fillWidth: true
        spacing: 14
        Repeater {
            model: s.services || []
            delegate: Row {
                required property var modelData
                spacing: 7
                Rectangle { width: 8; height: 8; radius: 4; anchors.verticalCenter: parent.verticalCenter; color: modelData.up ? Theme.good : Theme.crit }
                Text { text: modelData.name; color: modelData.up ? Theme.text : Theme.crit; font { family: Theme.fontUi; pixelSize: 12 } }
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Text { text: root.batteryLine; color: Theme.muted; Layout.fillWidth: true; elide: Text.ElideRight; font { family: Theme.fontUi; pixelSize: 12 } }
        Chip { text: flick.more ? "Less" : "More"; onClicked: flick.more = !flick.more }
    }

    ColumnLayout {
        visible: flick.more
        Layout.fillWidth: true
        spacing: 14
        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.hairline }
        AudioSection {}
        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.hairline }
        StatRow { label: "Graphics"; value: root.degrees(temps.gpu); tone: root.tone(temps.gpu || 0, 80, 90) }
        StatRow { label: "Storage"; value: root.degrees(temps.storage); tone: root.tone(temps.storage || 0, 65, 75) }
        StatRow { visible: bat !== null && bat.health !== null; label: "Battery health"; value: bat ? bat.health + "%" : "" }
        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.hairline }
        VpnToggles {}
        RowLayout {
            Layout.fillWidth: true; spacing: 8
            Text { text: "Pill"; color: Theme.muted; Layout.fillWidth: true; font { family: Theme.fontUi; pixelSize: Theme.sizeUi } }
            Chip { text: "Top"; selected: Sys.pillPosition === "top"; onClicked: Sys.setPill("top", Sys.pillReserve) }
            Chip { text: "Bottom"; selected: Sys.pillPosition === "bottom"; onClicked: Sys.setPill("bottom", Sys.pillReserve) }
        }
        Toggle {
            label: "Reserve space for the pill"
            on: Sys.pillReserve
            onFlipped: Sys.setPill(Sys.pillPosition, !Sys.pillReserve)
        }
    }

    }
}
