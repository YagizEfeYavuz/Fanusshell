// Günün, haftanın ve yılın ne kadarı geçti.
import QtQuick
import Quickshell
import qs.theme
import qs.services

Item {
    id: progress

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    readonly property real day: (clock.date.getHours() * 60 + clock.date.getMinutes()) / 1440
    readonly property real week: ((clock.date.getDay() + 6) % 7 + day) / 7
    readonly property real year: {
        const start = new Date(clock.date.getFullYear(), 0, 1);
        const end = new Date(clock.date.getFullYear() + 1, 0, 1);
        return (clock.date - start) / (end - start);
    }

    implicitWidth: 240
    implicitHeight: column.height + 32

    Column {
        id: column
        x: 16
        y: 16
        width: parent.width - 32
        spacing: 10

        Repeater {
            model: [{ label: I18n.t("Gün", "Day"), key: "day" }, { label: I18n.t("Hafta", "Week"), key: "week" }, { label: I18n.t("Yıl", "Year"), key: "year" }]

            Item {
                id: line
                required property var modelData
                readonly property real value: progress[modelData.key]
                width: column.width
                height: 30

                Text {
                    text: line.modelData.label
                    font.pixelSize: 12
                    color: Theme.on_surface
                }

                Text {
                    anchors.right: parent.right
                    text: "%" + Math.floor(line.value * 100)
                    font.pixelSize: 12
                    color: Theme.on_surface_variant
                }

                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 8
                    radius: 4
                    color: Theme.glassHigh

                    Rectangle {
                        width: Math.max(8, parent.width * line.value)
                        height: 8
                        radius: 4
                        color: Theme.primary
                        Behavior on width { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }
                    }
                }
            }
        }
    }
}
