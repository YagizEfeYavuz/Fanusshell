import QtQuick
import Quickshell.Bluetooth
import Quickshell.Networking
import qs.services

Item {
    readonly property real radius: height / 2
    readonly property var adapter: Bluetooth.defaultAdapter

    implicitWidth: row.width + 24
    implicitHeight: 76

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 8

        RoundButton {
            size: 52
            icon: Networking.wifiEnabled ? "wifi" : "wifi_off"
            active: Networking.wifiEnabled
            onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
        }
        RoundButton {
            size: 52
            icon: active ? "bluetooth" : "bluetooth_disabled"
            active: adapter?.enabled ?? false
            onClicked: if (adapter) adapter.enabled = !adapter.enabled
        }
        RoundButton {
            size: 52
            icon: Notifs.dnd ? "do_not_disturb_on" : "notifications"
            active: Notifs.dnd
            onClicked: Notifs.dnd = !Notifs.dnd
        }
        RoundButton {
            size: 52
            icon: "coffee"
            active: Prefs.keepAwake
            onClicked: Prefs.keepAwake = !Prefs.keepAwake
        }
    }
}
