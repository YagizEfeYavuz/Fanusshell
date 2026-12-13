// Android "hızlı ayar" karosu.
import QtQuick
import qs.theme

Rectangle {
    id: tile

    property string icon
    property string label
    property string detail
    property bool active: false

    signal clicked

    height: 60
    radius: active ? 20 : 30
    color: active ? Theme.primary : Theme.glassHigh
    scale: area.pressed ? 0.96 : 1

    Behavior on radius { SpringAnimation { spring: 4; damping: 0.35; epsilon: 0.1 } }
    Behavior on color { ColorAnimation { duration: 150 } }
    Behavior on scale { SpringAnimation { spring: 5; damping: 0.4; epsilon: 0.001 } }

    Text {
        id: glyph
        x: 18
        anchors.verticalCenter: parent.verticalCenter
        text: tile.icon
        font.family: "Material Symbols Rounded"
        font.pixelSize: 24
        color: tile.active ? Theme.on_primary : Theme.on_surface
    }

    Column {
        anchors { left: glyph.right; leftMargin: 10; right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }

        Text {
            width: parent.width
            elide: Text.ElideRight
            text: tile.label
            font.pixelSize: 13
            font.weight: Font.Medium
            color: tile.active ? Theme.on_primary : Theme.on_surface
        }

        Text {
            width: parent.width
            elide: Text.ElideRight
            text: tile.detail
            font.pixelSize: 11
            color: tile.active ? Theme.on_primary : Theme.on_surface_variant
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: tile.clicked()
    }
}
