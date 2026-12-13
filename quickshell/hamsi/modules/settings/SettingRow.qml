// İkon + başlık + açıklama; sağa istenen kontrol konur.
import QtQuick
import qs.theme

Rectangle {
    id: row

    property string icon
    property string title
    property string subtitle
    property bool active: false
    default property alias trailing: tail.data

    signal clicked

    width: parent?.width ?? 0
    height: 56
    radius: 16
    color: active ? Theme.secondary_container
        : area.containsMouse ? Theme.surface_container_high : "transparent"
    Behavior on color { ColorAnimation { duration: 120 } }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        onClicked: row.clicked()
    }

    Text {
        id: glyph
        x: 14
        anchors.verticalCenter: parent.verticalCenter
        text: row.icon
        font.family: "Material Symbols Rounded"
        font.pixelSize: 24
        color: row.active ? Theme.on_secondary_container : Theme.primary
    }

    Column {
        anchors {
            left: glyph.right
            leftMargin: 14
            right: tail.left
            rightMargin: 10
            verticalCenter: parent.verticalCenter
        }

        Text {
            width: parent.width
            elide: Text.ElideRight
            text: row.title
            font.pixelSize: 14
            color: row.active ? Theme.on_secondary_container : Theme.on_surface
        }

        Text {
            width: parent.width
            elide: Text.ElideRight
            visible: row.subtitle !== ""
            text: row.subtitle
            font.pixelSize: 12
            color: Theme.on_surface_variant
        }
    }

    Row {
        id: tail
        anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
        spacing: 8
    }
}
