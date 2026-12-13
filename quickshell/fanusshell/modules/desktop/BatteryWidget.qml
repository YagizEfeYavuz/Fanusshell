import QtQuick
import Quickshell.Services.UPower
import qs.theme
import qs.services

Item {
    id: battery

    readonly property var device: UPower.displayDevice
    readonly property bool present: device?.isLaptopBattery ?? false
    readonly property real level: present ? device.percentage : 0
    readonly property bool charging: present && !UPower.onBattery
    readonly property real radius: 48

    implicitWidth: 148
    implicitHeight: 148

    Ring {
        anchors { fill: parent; margins: 16 }
        stroke: 12
        value: battery.level
        accent: battery.level <= 0.2 && !battery.charging ? Theme.error : Theme.primary
    }

    Column {
        anchors.centerIn: parent

        Glyph {
            anchors.horizontalCenter: parent.horizontalCenter
            text: !battery.present ? "power" : battery.charging ? "bolt" : "battery_full"
            color: Theme.primary

            SequentialAnimation on scale {
                loops: Animation.Infinite
                running: battery.charging
                alwaysRunToEnd: true
                NumberAnimation { to: 1.25; duration: 700; easing.type: Easing.InOutSine }
                NumberAnimation { to: 1; duration: 700; easing.type: Easing.InOutSine }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: battery.present ? I18n.percent(Math.round(battery.level * 100)) : I18n.t("Priz", "Plugged in")
            font.pixelSize: 22
            font.weight: Font.Medium
            color: Theme.on_surface
        }
    }
}
