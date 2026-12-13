// Android'deki "kurabiye" kadranlı analog saat.
import QtQuick
import Quickshell
import qs.theme

Item {
    id: face

    readonly property bool bare: true

    implicitWidth: 210
    implicitHeight: 210

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    readonly property int hours: clock.date.getHours()
    readonly property int minutes: clock.date.getMinutes()
    readonly property int seconds: clock.date.getSeconds()

    Canvas {
        id: cookie
        anchors.fill: parent
        property color fill: Theme.primary_container
        onFillChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            c.reset();
            const cx = width / 2, cy = height / 2, base = width / 2 - 7;
            c.fillStyle = fill;
            c.beginPath();
            for (let i = 0; i <= 360; i++) {
                const a = i * Math.PI / 180;
                const r = base + 5 * Math.cos(12 * a);
                const x = cx + r * Math.cos(a), y = cy + r * Math.sin(a);
                i === 0 ? c.moveTo(x, y) : c.lineTo(x, y);
            }
            c.fill();
        }
    }

    component Hand: Rectangle {
        id: hand
        property real angle
        property real length
        x: face.width / 2 - width / 2
        y: face.height / 2 - length
        height: length + width / 2
        radius: width / 2
        antialiasing: true
        transform: Rotation {
            origin.x: width / 2
            origin.y: length
            angle: hand.angle
            Behavior on angle { RotationAnimation { duration: 300; direction: RotationAnimation.Shortest; easing.type: Easing.OutBack } }
        }
    }

    Hand { width: 16; length: 52; angle: (face.hours % 12) * 30 + face.minutes / 2; color: Theme.on_primary_container }
    Hand { width: 10; length: 76; angle: face.minutes * 6; color: Theme.primary }

    Item {
        anchors.fill: parent
        rotation: face.seconds * 6
        Behavior on rotation { RotationAnimation { duration: 400; direction: RotationAnimation.Clockwise; easing.type: Easing.OutBack } }

        Rectangle {
            x: parent.width / 2 - 6
            y: 20
            width: 12
            height: 12
            radius: 6
            color: Theme.primary
        }
    }
}
