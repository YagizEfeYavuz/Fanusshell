// Güç menüsündeki tek kart.
import QtQuick
import qs.theme

Rectangle {
    id: button

    required property string icon
    required property string label
    property bool selected: false
    property bool armed: false // onay bekliyor

    signal hovered
    signal clicked

    readonly property color contentColor: armed ? Theme.on_error_container
        : selected ? Theme.on_primary_container : Theme.on_surface

    implicitWidth: 128
    implicitHeight: 136
    // Seçilince köşeler yumuşar (Material "shape morph").
    radius: selected ? 44 : 24
    color: armed ? Theme.error_container
        : selected ? Theme.primary_container : Theme.surface_container_high
    scale: mouse.pressed ? 0.95 : 1

    Behavior on radius { SpringAnimation { spring: 4; damping: 0.35; epsilon: 0.1 } }
    Behavior on color { ColorAnimation { duration: 150 } }
    Behavior on scale { SpringAnimation { spring: 5; damping: 0.4; epsilon: 0.001 } }

    Column {
        anchors.centerIn: parent
        spacing: 10

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: button.icon // Material Symbols: ikon adı yazılır, font çizer
            font.family: "Material Symbols Rounded"
            font.pixelSize: 40
            color: button.contentColor
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: button.label
            font.pixelSize: 13
            font.weight: Font.Medium
            color: button.contentColor
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        // onEntered değil: menü imlecin altında açılınca seçim kaymasın.
        onPositionChanged: button.hovered()
        onClicked: button.clicked()
    }
}
