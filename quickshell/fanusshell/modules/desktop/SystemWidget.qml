import QtQuick
import qs.theme
import qs.services

Item {
    implicitWidth: row.width + 32
    implicitHeight: row.height + 28

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 14

        Repeater {
            model: [{ label: I18n.t("İşlemci", "CPU"), key: "cpu" }, { label: I18n.t("Bellek", "Memory"), key: "memory" }, { label: "Disk", key: "disk" }]

            Column {
                id: gauge
                required property var modelData
                readonly property real value: Widgets[modelData.key]
                spacing: 6

                Item {
                    width: 70
                    height: 70

                    Ring {
                        anchors.fill: parent
                        stroke: 8
                        value: gauge.value
                        accent: gauge.value > 0.9 ? Theme.error : Theme.primary
                    }

                    Text {
                        anchors.centerIn: parent
                        text: "%" + Math.round(gauge.value * 100)
                        font.pixelSize: 14
                        color: Theme.on_surface
                    }
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: gauge.modelData.label
                    font.pixelSize: 12
                    color: Theme.on_surface_variant
                }
            }
        }
    }
}
