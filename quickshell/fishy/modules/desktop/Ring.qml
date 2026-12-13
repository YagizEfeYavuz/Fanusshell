// Kalın, yuvarlak uçlu ilerleme halkası. value 0..1.
import QtQuick
import qs.theme

Item {
    id: ring

    property real value: 0
    property real stroke: 10
    property color accent: Theme.primary
    property real shown: value
    Behavior on shown { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }

    onShownChanged: canvas.requestPaint()
    onAccentChanged: canvas.requestPaint()

    Canvas {
        id: canvas
        anchors.fill: parent
        onPaint: {
            const c = getContext("2d");
            c.reset();
            const r = Math.min(width, height) / 2 - ring.stroke / 2;
            const start = -Math.PI / 2;
            c.lineWidth = ring.stroke;
            c.lineCap = "round";
            c.strokeStyle = Theme.glassHigh;
            c.beginPath();
            c.arc(width / 2, height / 2, r, 0, 2 * Math.PI);
            c.stroke();
            if (ring.shown > 0.001) {
                c.strokeStyle = ring.accent;
                c.beginPath();
                c.arc(width / 2, height / 2, r, start, start + 2 * Math.PI * Math.min(1, ring.shown));
                c.stroke();
            }
        }
    }
}
