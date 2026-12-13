// Masaüstü widget'larını ekleme/çıkarma.
import QtQuick
import qs.theme
import qs.services

Page {
    id: page
    title: "Widget'lar"

    Text {
        width: parent.width
        wrapMode: Text.WordWrap
        text: "Dokunarak ana ekrana ekle. Masaüstünde sürükleyip istediğin yere bırakabilirsin."
        font.pixelSize: 13
        color: Theme.on_surface_variant
    }

    Grid {
        id: grid
        columns: 3
        spacing: 10

        Repeater {
            model: Widgets.catalog

            Rectangle {
                id: tile
                required property var modelData
                required property int index
                readonly property bool on: Widgets.isOn(modelData.id)

                width: (page.width - 2 * grid.spacing) / 3
                height: 88
                radius: on ? 30 : 18
                color: on ? Theme.primary
                    : area.containsMouse ? Theme.surface_container_highest : Theme.surface_container
                scale: area.pressed ? 0.93 : 1
                Behavior on radius { NumberAnimation { duration: 320; easing.type: Easing.OutBack; easing.overshoot: 2.5 } }
                Behavior on color { ColorAnimation { duration: 180 } }
                Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack } }

                Column {
                    anchors.centerIn: parent
                    spacing: 6

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: tile.modelData.icon
                        font.family: "Material Symbols Rounded"
                        font.pixelSize: 30
                        color: tile.on ? Theme.on_primary : Theme.primary
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: tile.modelData.label
                        font.pixelSize: 13
                        color: tile.on ? Theme.on_primary : Theme.on_surface
                    }
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Widgets.toggle(tile.modelData.id)
                }
            }
        }
    }

    Card {
        SettingRow {
            icon: "location_on"
            title: "Hava durumu şehri"
            subtitle: "Yazdığın ad hava bilgisi için wttr.in'e gönderilir"

            Rectangle {
                width: 180
                height: 34
                radius: 17
                color: Theme.surface_container_high
                border.width: city.activeFocus ? 2 : 0
                border.color: Theme.primary

                TextInput {
                    id: city
                    anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    font.pixelSize: 13
                    color: Theme.on_surface
                    Component.onCompleted: text = Widgets.city
                    onEditingFinished: if (text.trim() !== Widgets.city) Widgets.setCity(text)
                }

                Text {
                    anchors { left: city.left; verticalCenter: parent.verticalCenter }
                    visible: city.text === "" && !city.activeFocus
                    text: "Şehir, sonra Enter"
                    font.pixelSize: 13
                    color: Theme.on_surface_variant
                }
            }
        }
        SettingRow {
            icon: "restart_alt"
            title: "Yerleri sıfırla"
            subtitle: "Açık widget'ları yeniden dizer"
            onClicked: Widgets.resetLayout()
        }
    }
}
