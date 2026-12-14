// Panel başlığındaki pil: Android'in Material You simgesi ve yüzde.
import QtQuick
import Quickshell.Services.UPower
import qs.theme
import qs.services

Row {
    id: battery

    property bool present: UPower.displayDevice?.isLaptopBattery ?? false
    property real level: UPower.displayDevice?.percentage ?? 0
    property bool onBattery: UPower.onBattery
    readonly property bool low: onBattery && level <= 0.2
    // Simgenin 0. basamağı dolu çizildiği için en az 1 kullanılır.
    readonly property string icon: "battery_android_" + (!onBattery ? "bolt"
        : level >= 0.95 ? "full" : Math.max(1, Math.min(6, Math.floor(level * 7))))

    visible: present
    spacing: 4

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: battery.icon
        font.family: "Material Symbols Rounded"
        font.pixelSize: 24
        font.variableAxes: ({ "FILL": 1 })
        color: battery.low ? Theme.error : Theme.primary
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: I18n.percent(Math.round(battery.level * 100))
        font.pixelSize: 13
        font.weight: Font.Medium
        color: battery.low ? Theme.error : Theme.on_surface
    }
}
