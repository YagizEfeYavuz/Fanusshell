// Güç menüsündeki tek kart.
import QtQuick
import qs.theme

Rectangle {
    id: button

    required property string icon
    required property string label
    property bool selected: false
    property bool armed: false // onay bekliyor
    property bool fired: false // onaylandı, komut birazdan çalışacak
    property string effect: ""  // seçilince simgenin yaptığı hareket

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
    scale: fired ? 1.18 : mouse.pressed ? 0.95 : selected ? 1.06 : 1

    Behavior on radius { SpringAnimation { spring: 4; damping: 0.35; epsilon: 0.1 } }
    Behavior on color { ColorAnimation { duration: 150 } }
    Behavior on scale { SpringAnimation { spring: 5; damping: 0.4; epsilon: 0.001 } }

    onSelectedChanged: if (selected) play()
    function play() {
        ({ shutdown: beat, reboot: spin, suspend: rock, logout: leave, lock: hop })[effect]?.restart();
    }

    // Her eylemin kendi hareketi.
    SequentialAnimation {
        id: beat
        loops: 2
        NumberAnimation { target: symbol; property: "scale"; to: 1.35; duration: 140; easing.type: Easing.OutQuad }
        NumberAnimation { target: symbol; property: "scale"; to: 1; duration: 200; easing.type: Easing.InOutQuad }
    }
    NumberAnimation { id: spin; target: symbol; property: "rotation"; from: 0; to: 360; duration: 640; easing.type: Easing.OutBack; easing.overshoot: 1 }
    SequentialAnimation {
        id: rock
        NumberAnimation { target: symbol; property: "rotation"; to: -28; duration: 220; easing.type: Easing.InOutSine }
        NumberAnimation { target: symbol; property: "rotation"; to: 18; duration: 300; easing.type: Easing.InOutSine }
        NumberAnimation { target: symbol; property: "rotation"; to: 0; duration: 280; easing.type: Easing.InOutSine }
    }
    SequentialAnimation {
        id: leave
        NumberAnimation { target: slide; property: "x"; to: 22; duration: 170; easing.type: Easing.InQuad }
        PropertyAction { target: slide; property: "x"; value: -22 }
        NumberAnimation { target: slide; property: "x"; to: 0; duration: 280; easing.type: Easing.OutBack }
    }
    SequentialAnimation {
        id: hop
        NumberAnimation { target: slide; property: "y"; to: -14; duration: 160; easing.type: Easing.OutQuad }
        NumberAnimation { target: slide; property: "y"; to: 0; duration: 380; easing.type: Easing.OutBounce }
    }

    // Onay beklerken düğme başını sallar.
    SequentialAnimation {
        running: button.armed
        loops: Animation.Infinite
        alwaysRunToEnd: true
        NumberAnimation { target: button; property: "rotation"; to: -5; duration: 70 }
        NumberAnimation { target: button; property: "rotation"; to: 5; duration: 110 }
        NumberAnimation { target: button; property: "rotation"; to: -3; duration: 90 }
        NumberAnimation { target: button; property: "rotation"; to: 0; duration: 80 }
        PauseAnimation { duration: 450 }
    }

    Column {
        anchors.centerIn: parent
        spacing: 10

        Text {
            id: symbol
            anchors.horizontalCenter: parent.horizontalCenter
            transform: Translate { id: slide }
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
