// Kalın Material kaydırıcı. value 0..1.
import QtQuick
import qs.theme

Item {
    id: control

    property string icon
    property string label
    property string valueText: Math.round(flow * 100) + "%"
    property real value: 0
    property real dragValue: 0
    // Sürüklerken dışarıdan gelen değer imlecin altından kaymasın.
    readonly property real shown: area.pressed ? dragValue : Math.max(0, Math.min(1, value))

    // Tuşla ya da başka yerden gelen değişiklik akarak görünür; sürüklerken anında.
    property real flow: shown
    Behavior on flow {
        enabled: !area.pressed
        NumberAnimation { duration: 280; easing.type: Easing.OutCubic }
    }

    signal moved(real v)
    signal released(real v)

    width: parent?.width ?? 0
    height: 62

    Text {
        x: 6
        text: control.label
        font.pixelSize: 13
        color: Theme.on_surface
    }

    Text {
        anchors { right: parent.right; rightMargin: 6 }
        text: control.valueText
        font.pixelSize: 12
        color: Theme.on_surface_variant
    }

    Rectangle {
        id: track
        y: area.pressed ? 21 : 24
        width: parent.width
        height: area.pressed ? 40 : 34
        radius: height / 2
        Behavior on height { NumberAnimation { duration: 200; easing.type: Easing.OutBack; easing.overshoot: 2.5 } }
        Behavior on y { NumberAnimation { duration: 200; easing.type: Easing.OutBack; easing.overshoot: 2.5 } }
        color: Theme.surface_container_highest

        Rectangle {
            width: Math.max(height, track.width * control.flow)
            height: parent.height
            radius: parent.radius
            color: Theme.primary
        }

        Text {
            id: glyph
            x: area.pressed ? 12 : 8
            Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
            anchors.verticalCenter: parent.verticalCenter
            onTextChanged: pop.restart()

            SequentialAnimation {
                id: pop
                NumberAnimation { target: glyph; property: "scale"; to: 1.35; duration: 110; easing.type: Easing.OutQuad }
                NumberAnimation { target: glyph; property: "scale"; to: 1; duration: 260; easing.type: Easing.OutBack }
            }
            text: control.icon
            font.family: "Material Symbols Rounded"
            font.pixelSize: 20
            color: Theme.on_primary
        }

        MouseArea {
            id: area
            anchors.fill: parent
            preventStealing: true // Flickable sürüklemeyi elimizden almasın
            function update(x) {
                control.dragValue = Math.max(0, Math.min(1, x / width));
                control.moved(control.dragValue);
            }
            onPressed: mouse => update(mouse.x)
            onPositionChanged: mouse => { if (pressed) update(mouse.x); }
            onReleased: control.released(control.dragValue)
        }
    }
}
