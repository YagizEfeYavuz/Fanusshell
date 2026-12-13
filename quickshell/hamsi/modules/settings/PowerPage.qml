import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import qs.theme
import qs.services

Page {
    id: page
    title: "Güç ve Ekran"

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
            label: "Ekran parlaklığı"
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
            title: "Uyanık tut"
            subtitle: "Açıkken ekran kilitlenmez ve uykuya geçmez"
            MSwitch {
                checked: Prefs.keepAwake
                onToggled: Prefs.keepAwake = !Prefs.keepAwake
            }
        }
        SettingRow {
            visible: page.battery?.isLaptopBattery ?? false
            icon: "battery_full"
            title: "Pil"
            subtitle: "%" + Math.round((page.battery?.percentage ?? 0) * 100)
                + (UPower.onBattery ? " · pilde" : " · prizde")
        }
    }

    Text {
        text: "Güç profili"
        font.pixelSize: 14
        color: Theme.on_surface_variant
    }

    Row {
        spacing: 8

        Chip {
            icon: "energy_savings_leaf"
            text: "Tasarruf"
            filled: PowerProfiles.profile === PowerProfile.PowerSaver
            onClicked: PowerProfiles.profile = PowerProfile.PowerSaver
        }
        Chip {
            icon: "balance"
            text: "Dengeli"
            filled: PowerProfiles.profile === PowerProfile.Balanced
            onClicked: PowerProfiles.profile = PowerProfile.Balanced
        }
        Chip {
            visible: PowerProfiles.hasPerformanceProfile
            icon: "rocket_launch"
            text: "Performans"
            filled: PowerProfiles.profile === PowerProfile.Performance
            onClicked: PowerProfiles.profile = PowerProfile.Performance
        }
    }
}
