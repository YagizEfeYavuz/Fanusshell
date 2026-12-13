// Masaüstü saati: duvar kağıdının üstünde, pencerelerin altında; tıklanmaz.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.UPower
import qs.theme

Variants {
    model: Quickshell.screens

    PanelWindow {
        required property var modelData
        screen: modelData

        anchors { top: true; left: true }
        margins { top: 56; left: 48 }
        implicitWidth: card.width
        implicitHeight: card.height
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.namespace: "fishy:clock"
        mask: Region {} // boş bölge: fare olayları alta geçer

        SystemClock {
            id: clock
            precision: SystemClock.Minutes
        }

        Rectangle {
            id: card
            width: column.width + 56
            height: column.height + 40
            radius: 44
            color: Theme.glass
            border.width: 1
            border.color: Theme.glassEdge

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
    }
}
