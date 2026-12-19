import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

// Tiles for the radios, Tailscale and auto-lock, plus brightness. State comes from sysstat.py (while the panel is open); each switch runs
// one command and then reads the real state back, so what you see is what the system reports.
//   qs -c orbit ipc call quick brightness <percent>     (also usable from a keybind)
ColumnLayout {
    id: root
    Layout.fillWidth: true
    spacing: 12

    signal manage(string tab)
    readonly property var q: (Sys.stats && Sys.stats.quick) || ({})
    property real holdUntil: 0          // keep the slider where it was dragged until the system catches up
    property int shown: 0
    property string error: ""

    readonly property int brightnessNow: q.brightness === undefined || q.brightness === null ? -1 : q.brightness
    onBrightnessNowChanged: if (Date.now() >= holdUntil && brightnessNow >= 0) shown = brightnessNow
    Component.onCompleted: if (brightnessNow >= 0) shown = brightnessNow

    // brightness: set at most every 100 ms while dragging; never below 1% (0 turns the backlight off)
    property int pending: -1
    function setBrightness(pct) {
        shown = Math.max(1, Math.min(100, Math.round(pct)))
        holdUntil = Date.now() + 1500
        pending = shown
        if (!briProc.running) flush.restart()
    }
    Timer { id: flush; interval: 100; onTriggered: root.sendBrightness() }
    function sendBrightness() {
        if (root.pending < 0 || briProc.running) return
        briProc.command = ["brightnessctl", "-q", "set", root.pending + "%"]
        root.pending = -1
        briProc.running = true
    }
    Process { id: briProc; onExited: { if (root.pending >= 0) root.sendBrightness(); else Sys.refreshStats() } }

    // switches: run the command, show its complaint if it fails, then re-read the state
    Process {
        id: sw
        stderr: StdioCollector { onStreamFinished: { var l = text.trim().split("\n").pop(); root.error = l } }
        onExited: code => { if (code === 0) root.error = ""; settle.restart() }
    }
    Timer { id: settle; interval: 700; onTriggered: Sys.refreshStats() }
    function run(cmd) { if (sw.running) return; root.error = ""; sw.command = cmd; sw.running = true }

    IpcHandler {
        target: "quick"
        function brightness(pct: int): void { root.setBrightness(pct) }
    }

    GridLayout {
        Layout.fillWidth: true
        columns: 2; rowSpacing: 10; columnSpacing: 10
        Tile {
            visible: root.q.wifi !== undefined && root.q.wifi !== null
            icon: root.q.wifi ? 0xF0928 : 0xF092D
            label: "Wi-Fi"
            sub: root.q.wifi ? (Sys.stats.wifi ? Sys.stats.wifi.ssid + "  ·  " + Sys.stats.wifi.signal + "%" : "Not connected") : "Off"
            on: root.q.wifi === true
            more: true
            onMoreClicked: root.manage("wifi")
            onClicked: root.run(["nmcli", "radio", "wifi", root.q.wifi ? "off" : "on"])
        }
        Tile {
            visible: root.q.bluetooth !== undefined && root.q.bluetooth !== null
            icon: root.q.bluetooth ? 0xF00AF : 0xF00B2
            label: "Bluetooth"
            sub: root.q.bluetooth ? ((root.q.bluetoothDevices || []).length ? root.q.bluetoothDevices.join(", ") : "No device") : "Off"
            on: root.q.bluetooth === true
            more: true
            onMoreClicked: root.manage("bluetooth")
            onClicked: root.run(["bluetoothctl", "power", root.q.bluetooth ? "off" : "on"])
        }
        Tile {
            visible: root.q.tailscale !== undefined && root.q.tailscale !== null
            icon: 0xF0582
            label: "Tailscale"
            sub: root.q.tailscale ? "Connected" : "Off"
            on: root.q.tailscale === true
            onClicked: root.run(["tailscale", root.q.tailscale ? "down" : "up"])
        }
        Tile {
            visible: root.q.idle !== undefined && root.q.idle !== null
            icon: root.q.idle ? 0xF033E : 0xF033F
            label: "Auto-lock"
            sub: root.q.idle ? "Locks after 5 min" : "Off"
            on: root.q.idle === true
            onClicked: root.run(["systemctl", "--user", root.q.idle ? "stop" : "start", "swayidle"])
        }
    }
    Text {
        visible: root.error.length > 0
        Layout.fillWidth: true
        text: root.error
        wrapMode: Text.WordWrap
        color: Theme.warn
        font { family: Theme.fontUi; pixelSize: 12 }
    }
    WideSlider {
        visible: root.brightnessNow >= 0
        icon: 0xF00E0
        value: root.shown / 100
        onMoved: v => root.setBrightness(v * 100)
    }
}
