// Kalın Material kaydırıcı. value 0..1.
import QtQuick
import qs.theme

Item {
    id: control

    property string icon
    property string label
    property string valueText: Math.round(shown * 100) + "%"
    property real value: 0
    property real dragValue: 0
    // Sürüklerken dışarıdan gelen değer imlecin altından kaymasın.
    readonly property real shown: area.pressed ? dragValue : Math.max(0, Math.min(1, value))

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
        y: 24
        width: parent.width
        height: 34
        radius: 17
        color: Theme.surface_container_highest

        Rectangle {
            width: Math.max(height, track.width * control.shown)
            height: parent.height
            radius: parent.radius
            color: Theme.primary
        }

        Text {
            x: 8
            anchors.verticalCenter: parent.verticalCenter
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
