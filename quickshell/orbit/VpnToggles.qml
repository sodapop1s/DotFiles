import QtQuick
import QtQuick.Layouts
import Quickshell.Io

// One switch per VPN saved in NetworkManager; takes no space when there are none.
ColumnLayout {
    id: root
    Layout.fillWidth: true
    readonly property var vpns: (Sys.stats && Sys.stats.quick && Sys.stats.quick.vpns) || []
    visible: vpns.length > 0
    Process { id: proc; onExited: Sys.refreshStats() }
    Repeater {
        model: root.vpns
        delegate: Toggle {
            required property var modelData
            label: modelData.name
            sub: "VPN"
            on: modelData.on
            onFlipped: { if (proc.running) return; proc.command = ["nmcli", "connection", modelData.on ? "down" : "up", "id", modelData.name]; proc.running = true }
        }
    }
}
