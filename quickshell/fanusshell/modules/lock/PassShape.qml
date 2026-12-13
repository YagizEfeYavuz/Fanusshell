// Parolanın her karakteri için bir Material şekli (sddm/fanusshell/PassShape.qml ile aynı).
import QtQuick

Canvas {
    id: shape

    property int kind: 0
    property color fill

    width: 20
    height: 20
    onFillChanged: requestPaint()

    // kind: yuvarlak, yonca, kare, kurabiye, üçgen, beşgen
    onPaint: {
        const c = getContext("2d");
        const m = width / 2;
        c.reset();
        c.fillStyle = fill;
        c.strokeStyle = fill;
        c.lineJoin = "round";
        c.beginPath();

        const lobes = [0, 4, 0, 8][kind % 6];
        const sides = [0, 0, 4, 0, 3, 5][kind % 6];

        if (sides) {
            // Köşeleri yuvarlamak için kalın, yuvarlak birleşimli kontur.
            const stroke = width * 0.22;
            const r = (m - stroke / 2) * (sides === 3 ? 1.12 : 1.0);
            const turn = sides === 4 ? Math.PI / 4 : -Math.PI / 2;
            const dy = sides === 3 ? width * 0.08 : 0;
            for (let i = 0; i < sides; i++) {
                const a = turn + i * 2 * Math.PI / sides;
                c.lineTo(m + r * Math.cos(a), m + dy + r * Math.sin(a));
            }
            c.closePath();
            c.lineWidth = stroke;
            c.stroke();
        } else {
            const depth = lobes === 4 ? 0.2 : lobes === 8 ? 0.09 : 0;
            for (let i = 0; i <= 96; i++) {
                const a = i * 2 * Math.PI / 96;
                const r = m * (1 - depth + depth * Math.cos(lobes * a));
                c.lineTo(m + r * Math.cos(a), m + r * Math.sin(a));
            }
            c.closePath();
        }
        c.fill();
    }

    NumberAnimation on scale { from: 0; to: 1; duration: 320; easing.type: Easing.OutBack; easing.overshoot: 2.4 }
    NumberAnimation on rotation { from: -90; to: 0; duration: 320; easing.type: Easing.OutCubic }
}
