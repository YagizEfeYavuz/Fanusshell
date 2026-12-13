// Hap biçimli düğme.
import QtQuick
import qs.theme

Rectangle {
    id: chip

    property string text
    property string icon
    property bool filled: false

    signal clicked

    implicitWidth: content.width + 28
    implicitHeight: 34
    radius: 17
    color: filled ? Theme.primary
        : area.containsMouse ? Theme.surface_container_highest : Theme.surface_container_high

    Row {
        id: content
        anchors.centerIn: parent
        spacing: 6

        Text {
            visible: chip.icon !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: chip.icon
            font.family: "Material Symbols Rounded"
            font.pixelSize: 18
            color: chip.filled ? Theme.on_primary : Theme.on_surface
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: chip.text
            font.pixelSize: 13
            color: chip.filled ? Theme.on_primary : Theme.on_surface
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: chip.clicked()
    }
}
