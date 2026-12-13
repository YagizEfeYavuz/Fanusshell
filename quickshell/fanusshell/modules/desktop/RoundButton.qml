// Yuvarlak widget düğmesi; basınca ezilir, açıkken köşeli hale geçer.
import QtQuick
import qs.theme

Rectangle {
    id: button

    property string icon
    property int size: 44
    property bool active: false

    signal clicked

    implicitWidth: size
    implicitHeight: size
    radius: active ? size * 0.32 : size / 2
    color: active ? Theme.primary : area.containsMouse ? Theme.surface_container_highest : Theme.glassHigh
    scale: area.pressed ? 0.88 : 1
    Behavior on radius { NumberAnimation { duration: 240; easing.type: Easing.OutBack; easing.overshoot: 2.5 } }
    Behavior on color { ColorAnimation { duration: 150 } }
    Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutBack } }

    Glyph {
        anchors.centerIn: parent
        text: button.icon
        size: Math.round(button.size * 0.5)
        color: button.active ? Theme.on_primary : Theme.on_surface
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}
