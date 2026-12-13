// Üst üste iki satırlı büyük saat.
import QtQuick
import Quickshell
import Quickshell.Services.UPower
import qs.theme
import qs.services

Item {
    readonly property real radius: 44

    implicitWidth: column.width + 56
    implicitHeight: column.height + 40

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Column {
        id: column
        anchors.centerIn: parent
        spacing: 2

        Text {
            text: Qt.formatDateTime(clock.date, "HH")
            font.pixelSize: 92
            font.weight: Font.Bold
            lineHeight: 0.85
            color: Theme.primary
        }

        Text {
            text: Qt.formatDateTime(clock.date, "mm")
            font.pixelSize: 92
            font.weight: Font.Light
            lineHeight: 0.85
            color: Theme.on_surface
        }

        Text {
            topPadding: 6
            text: clock.date.toLocaleDateString(I18n.locale, I18n.dayFormat)
            font.pixelSize: 15
            color: Theme.on_surface
        }

        Text {
            visible: UPower.displayDevice?.isLaptopBattery ?? false
            text: I18n.t("Pil ", "Battery ") + I18n.percent(Math.round((UPower.displayDevice?.percentage ?? 0) * 100))
            font.pixelSize: 12
            color: Theme.on_surface_variant
        }
    }
}
