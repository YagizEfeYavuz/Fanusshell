// Android "hızlı ayar" karosu.
import QtQuick
import Quickshell.Widgets
import qs.theme

Rectangle {
    id: tile

    property string icon
    property string label
    property string detail
    property bool active: false
    property string effect: ""   // "wifi" | "bluetooth" | "coffee" | "dnd"
    property bool live: true     // panel kapalıyken sürekli animasyon çalışmasın
    readonly property color ink: active ? Theme.on_primary : Theme.on_surface

    signal clicked

    height: 60
    radius: active ? 20 : 30
    color: active ? Theme.primary : Theme.glassHigh
    scale: area.pressed ? 0.93 : 1

    // Her karo açılıp kapanırken kendine özgü bir hareket yapar.
    onActiveChanged: {
        if (effect === "wifi")
            (active ? signalUp : signalDown).restart();
        else if (effect === "bluetooth")
            pair.restart();
        else if (effect === "coffee")
            wobble.restart();
        else if (effect === "dnd")
            (active ? doze : ring).restart();
    }

    Behavior on radius { SpringAnimation { spring: 4; damping: 0.35; epsilon: 0.1 } }
    Behavior on color { ColorAnimation { duration: 150 } }
    Behavior on scale { SpringAnimation { spring: 5; damping: 0.4; epsilon: 0.001 } }

    ClippingRectangle {
        anchors.fill: parent
        radius: tile.radius
        color: "transparent"

        Rectangle {
            id: ripple
            property real cx: 0
            property real cy: 0
            x: cx - width / 2
            y: cy - height / 2
            width: 0
            height: width
            radius: width / 2
            opacity: 0
            color: tile.active ? Theme.on_primary : Theme.on_surface
        }
    }

    ParallelAnimation {
        id: splash
        NumberAnimation { target: ripple; property: "width"; from: 20; to: tile.width * 2.2; duration: 440; easing.type: Easing.OutCubic }
        NumberAnimation { target: ripple; property: "opacity"; from: 0.26; to: 0; duration: 520 }
    }

    // Wi-Fi: çubuklar tek tek dolar, halkalar yayılır.
    SequentialAnimation {
        id: signalUp
        PropertyAction { target: glyph; property: "frame"; value: "wifi_1_bar" }
        ParallelAnimation {
            NumberAnimation { target: waveA; property: "progress"; from: 0; to: 1; duration: 620; easing.type: Easing.OutCubic }
            SequentialAnimation {
                PauseAnimation { duration: 170 }
                PropertyAction { target: glyph; property: "frame"; value: "wifi_2_bar" }
                NumberAnimation { target: waveB; property: "progress"; from: 0; to: 1; duration: 620; easing.type: Easing.OutCubic }
            }
            SequentialAnimation {
                PauseAnimation { duration: 360 }
                PropertyAction { target: glyph; property: "frame"; value: "" }
                NumberAnimation { target: glyph; property: "scale"; to: 1.35; duration: 110 }
                NumberAnimation { target: glyph; property: "scale"; to: 1; duration: 240; easing.type: Easing.OutBack }
            }
        }
    }
    SequentialAnimation {
        id: signalDown
        PropertyAction { target: glyph; property: "frame"; value: "wifi_2_bar" }
        NumberAnimation { target: waveA; property: "progress"; from: 1; to: 0; duration: 260; easing.type: Easing.InCubic }
        PropertyAction { target: glyph; property: "frame"; value: "wifi_1_bar" }
        PauseAnimation { duration: 130 }
        PropertyAction { target: glyph; property: "frame"; value: "" }
    }

    // Bluetooth: simge madeni para gibi döner, iki nokta yanlara fırlar.
    ParallelAnimation {
        id: pair
        NumberAnimation { target: coin; property: "angle"; from: 0; to: 360; duration: 620; easing.type: Easing.OutCubic }
        NumberAnimation { target: box; property: "spread"; from: 0; to: 1; duration: 620; easing.type: Easing.OutQuad }
    }

    // Uyanık tut: fincan sallanır; açıkken üstünden buhar tüter.
    SequentialAnimation {
        id: wobble
        NumberAnimation { target: glyph; property: "rotation"; to: -26; duration: 110 }
        NumberAnimation { target: glyph; property: "rotation"; to: 20; duration: 160 }
        NumberAnimation { target: glyph; property: "rotation"; to: -10; duration: 140 }
        NumberAnimation { target: glyph; property: "rotation"; to: 0; duration: 160; easing.type: Easing.OutBack }
    }

    // Rahatsız etme: açılınca "z"ler uçar, kapanınca zil çalar.
    ParallelAnimation {
        id: doze
        NumberAnimation { target: box; property: "sleep"; from: 0; to: 1; duration: 1100 }
        SequentialAnimation {
            NumberAnimation { target: glyph; property: "scale"; to: 0.6; duration: 140 }
            NumberAnimation { target: glyph; property: "scale"; to: 1; duration: 320; easing.type: Easing.OutBack; easing.overshoot: 3 }
        }
    }
    SequentialAnimation {
        id: ring
        NumberAnimation { target: swing; property: "angle"; to: 34; duration: 90 }
        NumberAnimation { target: swing; property: "angle"; to: -28; duration: 140 }
        NumberAnimation { target: swing; property: "angle"; to: 20; duration: 130 }
        NumberAnimation { target: swing; property: "angle"; to: -12; duration: 120 }
        NumberAnimation { target: swing; property: "angle"; to: 0; duration: 140; easing.type: Easing.OutQuad }
    }

    Item {
        id: box
        x: 18
        width: 24
        height: 24
        anchors.verticalCenter: parent.verticalCenter

        property real spread: 0
        property real sleep: 0

        Rectangle {
            id: waveA
            property real progress: 0
            anchors.centerIn: parent
            width: 14 + 36 * progress
            height: width
            radius: width / 2
            color: "transparent"
            border.width: 2
            border.color: tile.ink
            opacity: progress > 0 && progress < 1 ? 0.7 * (1 - progress) : 0
        }
        Rectangle {
            id: waveB
            property real progress: 0
            anchors.centerIn: parent
            width: 14 + 36 * progress
            height: width
            radius: width / 2
            color: "transparent"
            border.width: 2
            border.color: tile.ink
            opacity: progress > 0 && progress < 1 ? 0.7 * (1 - progress) : 0
        }

        Repeater {
            model: [-1, 1]
            Rectangle {
                required property int modelData
                x: 9 + modelData * 22 * box.spread
                y: 9
                width: 6
                height: 6
                radius: 3
                color: tile.ink
                opacity: box.spread > 0 && box.spread < 1 ? 1 - box.spread : 0
            }
        }

        Repeater {
            model: 3
            Rectangle {
                id: steam
                required property int index
                property real t: 0
                x: 6 + index * 5 + Math.sin(t * 6 + index) * 2.5
                y: 1 - 15 * t
                width: 4
                height: 4
                radius: 2
                color: tile.ink
                opacity: tile.effect === "coffee" && tile.active && t > 0 ? Math.sin(t * Math.PI) * 0.8 : 0

                SequentialAnimation {
                    running: tile.effect === "coffee" && tile.active && tile.live
                    onRunningChanged: if (!running) steam.t = 0
                    PauseAnimation { duration: steam.index * 420 }
                    NumberAnimation { target: steam; property: "t"; from: 0; to: 1; duration: 1300; loops: Animation.Infinite }
                }
            }
        }

        Repeater {
            model: 3
            Text {
                required property int index
                readonly property real t: Math.max(0, Math.min(1, box.sleep * 1.6 - index * 0.28))
                x: 16 + index * 5 + 6 * t
                y: 2 - 20 * t
                text: "z"
                font.pixelSize: 9 + index * 2
                font.weight: Font.Bold
                color: tile.ink
                opacity: t > 0 && t < 1 ? Math.sin(t * Math.PI) : 0
            }
        }

        Text {
            id: glyph
            property string frame: "" // animasyon sırasında gösterilen ara simge
            anchors.centerIn: parent
            text: frame || tile.icon
            font.family: "Material Symbols Rounded"
            font.pixelSize: 24
            color: tile.ink
            transform: [
                Rotation { id: coin; origin.x: glyph.width / 2; origin.y: glyph.height / 2; axis { x: 0; y: 1; z: 0 } },
                Rotation { id: swing; origin.x: glyph.width / 2; origin.y: 0 }
            ]
        }
    }

    Column {
        anchors { left: box.right; leftMargin: 10; right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }

        Text {
            width: parent.width
            elide: Text.ElideRight
            text: tile.label
            font.pixelSize: 13
            font.weight: Font.Medium
            color: tile.active ? Theme.on_primary : Theme.on_surface
        }

        Text {
            width: parent.width
            elide: Text.ElideRight
            text: tile.detail
            font.pixelSize: 11
            color: tile.active ? Theme.on_primary : Theme.on_surface_variant
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onPressed: mouse => {
            ripple.cx = mouse.x;
            ripple.cy = mouse.y;
            splash.restart();
        }
        onClicked: tile.clicked()
    }
}
