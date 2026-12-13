import QtQuick
import Quickshell.Bluetooth
import qs.theme
import qs.services

Page {
    id: page
    title: "Bluetooth"

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var devices: Bluetooth.devices.values.filter(d => d.deviceName !== "")
        .sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired) || a.name.localeCompare(b.name))

    Component.onDestruction: if (adapter) adapter.discovering = false

    function pick(device) {
        if (device.connected) {
            device.disconnect();
        } else if (device.paired) {
            device.connect();
        } else {
            device.trusted = true;
            device.pair();
        }
    }

    Card {
        SettingRow {
            icon: "bluetooth"
            title: "Bluetooth"
            subtitle: !page.adapter ? I18n.t("Bağdaştırıcı bulunamadı", "No adapter found") : page.adapter.enabled ? I18n.t("Açık", "On") : I18n.t("Kapalı", "Off")
            MSwitch {
                checked: page.adapter?.enabled ?? false
                onToggled: if (page.adapter) page.adapter.enabled = !page.adapter.enabled
            }
        }
    }

    Chip {
        visible: page.adapter?.enabled ?? false
        icon: "search"
        text: page.adapter?.discovering ? I18n.t("Aranıyor… (durdur)", "Searching… (stop)") : I18n.t("Cihaz ara", "Search for devices")
        filled: page.adapter?.discovering ?? false
        onClicked: page.adapter.discovering = !page.adapter.discovering
    }

    Card {
        visible: (page.adapter?.enabled ?? false) && page.devices.length > 0

        Repeater {
            model: page.devices

            SettingRow {
                required property var modelData
                icon: modelData.icon.startsWith("audio") ? "headphones"
                    : modelData.icon === "phone" ? "smartphone"
                    : modelData.icon === "input-mouse" ? "mouse"
                    : modelData.icon === "input-keyboard" ? "keyboard"
                    : modelData.icon === "input-gaming" ? "sports_esports" : "bluetooth"
                title: modelData.name
                subtitle: modelData.pairing ? I18n.t("Eşleştiriliyor…", "Pairing…")
                    : modelData.connected ? I18n.t("Bağlı", "Connected") + (modelData.batteryAvailable ? " · pil %" + Math.round(modelData.battery * 100) : "")
                    : modelData.paired ? I18n.t("Eşleşmiş", "Paired") : I18n.t("Yeni cihaz — eşleştirmek için tıkla", "New device — click to pair")
                active: modelData.connected
                onClicked: page.pick(modelData)
            }
        }
    }
}
