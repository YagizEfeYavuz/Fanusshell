import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import qs.theme
import qs.services

Page {
    id: page
    title: I18n.t("Güç ve Ekran", "Power and display")

    property real brightness: 0
    readonly property var battery: UPower.displayDevice

    // brightnessctl -m çıktısı: cihaz,sınıf,ham,yüzde%,en-çok
    Process {
        command: ["brightnessctl", "-m"]
        running: true
        stdout: StdioCollector { onStreamFinished: page.brightness = parseInt(text.split(",")[3]) / 100 }
    }

    Card {
        MSlider {
            label: I18n.t("Ekran parlaklığı", "Screen brightness")
            icon: "brightness_6"
            value: page.brightness
            onMoved: v => {
                page.brightness = v;
                // En az %1: ekran tamamen kararmasın.
                Quickshell.execDetached(["brightnessctl", "-q", "set", Math.max(1, Math.round(v * 100)) + "%"]);
            }
        }
    }

    Card {
        SettingRow {
            icon: "coffee"
            title: I18n.t("Uyanık tut", "Keep awake")
            subtitle: I18n.t("Açıkken ekran kilitlenmez ve uykuya geçmez", "While on, the screen will not lock or sleep")
            MSwitch {
                checked: Prefs.keepAwake
                onToggled: Prefs.keepAwake = !Prefs.keepAwake
            }
        }
        SettingRow {
            visible: page.battery?.isLaptopBattery ?? false
            icon: "battery_full"
            title: I18n.t("Pil", "Battery")
            subtitle: "%" + Math.round((page.battery?.percentage ?? 0) * 100)
                + (UPower.onBattery ? " · pilde" : " · prizde")
        }
    }

    Text {
        text: I18n.t("Güç profili", "Power profile")
        font.pixelSize: 14
        color: Theme.on_surface_variant
    }

    Row {
        spacing: 8

        Chip {
            icon: "energy_savings_leaf"
            text: I18n.t("Tasarruf", "Power saver")
            filled: PowerProfiles.profile === PowerProfile.PowerSaver
            onClicked: PowerProfiles.profile = PowerProfile.PowerSaver
        }
        Chip {
            icon: "balance"
            text: I18n.t("Dengeli", "Balanced")
            filled: PowerProfiles.profile === PowerProfile.Balanced
            onClicked: PowerProfiles.profile = PowerProfile.Balanced
        }
        Chip {
            visible: PowerProfiles.hasPerformanceProfile
            icon: "rocket_launch"
            text: I18n.t("Performans", "Performance")
            filled: PowerProfiles.profile === PowerProfile.Performance
            onClicked: PowerProfiles.profile = PowerProfile.Performance
        }
    }
}
