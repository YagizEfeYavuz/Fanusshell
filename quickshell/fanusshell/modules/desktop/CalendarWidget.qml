import QtQuick
import Quickshell
import qs.theme
import qs.services

Item {
    id: calendar

    property int offset: 0 // bu aydan kaç ay ileri/geri

    SystemClock {
        id: clock
        precision: SystemClock.Hours
    }

    readonly property date month: new Date(clock.date.getFullYear(), clock.date.getMonth() + offset, 1)
    readonly property int lead: (month.getDay() + 6) % 7 // hafta pazartesi başlar
    readonly property int days: new Date(month.getFullYear(), month.getMonth() + 1, 0).getDate()

    implicitWidth: 7 * 32 + 32
    implicitHeight: column.height + 28

    Column {
        id: column
        x: 16
        y: 14
        spacing: 6

        Item {
            width: 7 * 32
            height: 30

            Text {
                x: 6
                anchors.verticalCenter: parent.verticalCenter
                text: calendar.month.toLocaleDateString(I18n.locale, "MMMM yyyy")
                font.pixelSize: 15
                font.weight: Font.Medium
                color: Theme.on_surface
            }

            Row {
                anchors.right: parent.right
                spacing: 4
                RoundButton { size: 28; icon: "chevron_left"; onClicked: calendar.offset-- }
                RoundButton { size: 28; icon: "chevron_right"; onClicked: calendar.offset++ }
            }
        }

        Row {
            Repeater {
                model: I18n.english ? ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"] : ["Pt", "Sa", "Ça", "Pe", "Cu", "Ct", "Pz"]
                Text {
                    required property string modelData
                    width: 32
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    font.pixelSize: 11
                    color: Theme.on_surface_variant
                }
            }
        }

        Grid {
            columns: 7

            Repeater {
                model: 42

                Item {
                    id: cell
                    required property int index
                    readonly property int day: index - calendar.lead + 1
                    readonly property bool valid: day >= 1 && day <= calendar.days
                    readonly property bool today: valid && calendar.offset === 0 && day === clock.date.getDate()

                    width: 32
                    height: 28
                    visible: index < Math.ceil((calendar.lead + calendar.days) / 7) * 7

                    Rectangle {
                        anchors.centerIn: parent
                        width: 26
                        height: 26
                        radius: 13
                        visible: cell.today
                        color: Theme.primary
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: cell.valid
                        text: cell.day
                        font.pixelSize: 12
                        color: cell.today ? Theme.on_primary : Theme.on_surface
                    }
                }
            }
        }
    }
}
