// Üst üste iki satırlı büyük saat.
import QtQuick
import Quickshell
import Quickshell.Services.UPower
import qs.theme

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
            text: clock.date.toLocaleDateString(Qt.locale("tr_TR"), "d MMMM dddd")
            font.pixelSize: 15
            color: Theme.on_surface
        }

        Text {
            visible: UPower.displayDevice?.isLaptopBattery ?? false
            text: "Pil %" + Math.round((UPower.displayDevice?.percentage ?? 0) * 100)
            font.pixelSize: 12
            color: Theme.on_surface_variant
        }
    }
}
