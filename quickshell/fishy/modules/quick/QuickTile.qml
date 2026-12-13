// Android "hızlı ayar" karosu.
import QtQuick
import Quickshell.Widgets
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
    scale: area.pressed ? 0.93 : 1

    onActiveChanged: flip.restart()

    Behavior on radius { SpringAnimation { spring: 4; damping: 0.35; epsilon: 0.1 } }
    Behavior on color { ColorAnimation { duration: 150 } }
    Behavior on scale { SpringAnimation { spring: 5; damping: 0.4; epsilon: 0.001 } }

    ClippingRectangle {
        anchors.fill: parent
        radius: tile.radius
        color: "transparent"

        Rectangle {
            id: ripple
            property real cx: 0
            property real cy: 0
            x: cx - width / 2
            y: cy - height / 2
            width: 0
            height: width
            radius: width / 2
            opacity: 0
            color: tile.active ? Theme.on_primary : Theme.on_surface
        }
    }

    ParallelAnimation {
        id: splash
        NumberAnimation { target: ripple; property: "width"; from: 20; to: tile.width * 2.2; duration: 440; easing.type: Easing.OutCubic }
        NumberAnimation { target: ripple; property: "opacity"; from: 0.26; to: 0; duration: 520 }
    }

    SequentialAnimation {
        id: flip
        ParallelAnimation {
            NumberAnimation { target: glyph; property: "scale"; to: 1.4; duration: 120; easing.type: Easing.OutQuad }
            NumberAnimation { target: glyph; property: "rotation"; from: -25; to: 0; duration: 360; easing.type: Easing.OutBack }
        }
        NumberAnimation { target: glyph; property: "scale"; to: 1; duration: 260; easing.type: Easing.OutBack }
    }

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
        onPressed: mouse => {
            ripple.cx = mouse.x;
            ripple.cy = mouse.y;
            splash.restart();
        }
        onClicked: tile.clicked()
    }
}
