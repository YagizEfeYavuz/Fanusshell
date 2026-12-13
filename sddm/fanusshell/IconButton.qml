// Yuvarlak cam düğme; adı üzerine gelince ya da klavyeyle odaklanınca görünür.
import QtQuick

Rectangle {
    id: button

    property string icon
    property string label
    property color ink
    property color accent
    property color onAccent
    property color base

    readonly property bool lit: area.containsMouse || activeFocus

    signal clicked

    width: 52
    height: 52
    radius: lit ? 18 : 26
    color: lit ? accent : base
    activeFocusOnTab: visible

    Behavior on radius { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
    Behavior on color { ColorAnimation { duration: 150 } }

    Keys.onReturnPressed: clicked()
    Keys.onSpacePressed: clicked()

    Text {
        anchors.centerIn: parent
        text: button.icon
        font.family: "Material Symbols Rounded"
        font.pixelSize: 24
        color: button.lit ? button.onAccent : button.ink
    }

    Text {
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.top; bottomMargin: 8 }
        visible: button.lit
        text: button.label
        font.family: "Rubik"
        font.pixelSize: 13
        color: button.ink
        style: Text.Outline
        styleColor: Qt.rgba(0, 0, 0, 0.5)
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}
