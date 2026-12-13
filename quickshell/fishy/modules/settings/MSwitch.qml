// Material 3 anahtarı.
import QtQuick
import qs.theme

Rectangle {
    id: control

    property bool checked: false
    signal toggled

    implicitWidth: 52
    implicitHeight: 30
    radius: 15
    color: checked ? Theme.primary : Theme.surface_container_highest
    border.width: checked ? 0 : 2
    border.color: Theme.outline

    Rectangle {
        width: control.checked ? 22 : 16
        height: width
        radius: width / 2
        x: control.checked ? control.width - width - 4 : 7
        anchors.verticalCenter: parent.verticalCenter
        color: control.checked ? Theme.on_primary : Theme.outline
        Behavior on x { SpringAnimation { spring: 4; damping: 0.4 } }
        Behavior on width { NumberAnimation { duration: 120 } }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: control.toggled()
    }
}
