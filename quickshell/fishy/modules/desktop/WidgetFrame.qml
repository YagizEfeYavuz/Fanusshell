// Bir widget'ın kabı: yer, sürükleme, giriş/çıkış animasyonu ve kaldırma düğmesi.
import QtQuick
import Quickshell
import qs.theme
import qs.services

Item {
    id: frame

    required property var modelData
    required property int index
    property var board

    readonly property string key: modelData.id
    readonly property bool on: Widgets.isOn(key)
    readonly property var body: loader.item
    property bool placed: false
    property real targetX: 0
    property real targetY: 0
    property real appear: 0

    readonly property Region hitbox: Region {
        x: Math.round(frame.targetX)
        y: Math.round(frame.targetY)
        width: frame.on && frame.placed ? Math.round(frame.width) : 0
        height: frame.on && frame.placed ? Math.round(frame.height) : 0
    }

    function place() {
        if (!on || !body || width <= 0 || board.width <= 0)
            return;
        const saved = Widgets.position(key);
        const home = modelData.x !== undefined ? { x: modelData.x, y: modelData.y } : null;
        const spot = saved ?? home ?? board.freeSpot(frame);
        const px = Math.max(0, Math.min(spot.x, board.width - width));
        const py = Math.max(0, Math.min(spot.y, board.height - height));
        targetX = px;
        targetY = py;
        x = px;
        y = py;
        placed = true;
        if (!saved)
            Widgets.move(key, px, py);
    }

    width: body?.implicitWidth ?? 0
    height: body?.implicitHeight ?? 0
    visible: placed && appear > 0
    z: grab.drag.active ? 10 : hover.hovered ? 2 : 1
    opacity: Math.min(1, appear)

    property real lift: grab.drag.active ? 1.05 : hover.hovered ? 1.012 : 1
    Behavior on lift { NumberAnimation { duration: 220; easing.type: Easing.OutBack; easing.overshoot: 2 } }
    scale: (0.7 + 0.3 * appear) * lift
    rotation: grab.drag.active ? 1.2 : 0
    Behavior on rotation { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

    Behavior on x {
        enabled: frame.placed && !grab.drag.active
        SpringAnimation { spring: 3; damping: 0.28; epsilon: 0.5 }
    }
    Behavior on y {
        enabled: frame.placed && !grab.drag.active
        SpringAnimation { spring: 3; damping: 0.28; epsilon: 0.5 }
    }

    onOnChanged: {
        if (on) {
            leave.stop();
            Qt.callLater(place);
            enter.restart();
        } else {
            enter.stop();
            leave.restart();
        }
    }
    Component.onCompleted: if (on) enter.start()

    SequentialAnimation {
        id: enter
        PauseAnimation { duration: 40 + frame.index * 45 }
        NumberAnimation {
            target: frame; property: "appear"; to: 1
            duration: 460; easing.type: Easing.OutBack; easing.overshoot: 1.7
        }
    }
    NumberAnimation { id: leave; target: frame; property: "appear"; to: 0; duration: 180; easing.type: Easing.InCubic }

    HoverHandler { id: hover }

    Rectangle {
        anchors.fill: parent
        visible: !(frame.body?.bare ?? false)
        radius: frame.body?.radius ?? 32
        color: frame.body?.tone ?? Theme.glass
        border.width: grab.drag.active ? 2 : 1
        border.color: grab.drag.active ? Theme.primary : Theme.glassEdge
    }

    // İçeriğin altında: düğme ve kaydırıcılar kendi tıklamalarını alır.
    MouseArea {
        id: grab
        property bool moved: false

        anchors.fill: parent
        cursorShape: drag.active ? Qt.ClosedHandCursor : Qt.ArrowCursor
        drag.target: frame
        drag.threshold: 6
        drag.minimumX: 0
        drag.minimumY: 0
        drag.maximumX: (frame.board?.width ?? 0) - frame.width
        drag.maximumY: (frame.board?.height ?? 0) - frame.height
        onPressed: moved = false
        onPositionChanged: if (drag.active) moved = true
        onReleased: {
            if (!moved)
                return;
            const sx = Math.min(Math.round(frame.x / 8) * 8, drag.maximumX);
            const sy = Math.min(Math.round(frame.y / 8) * 8, drag.maximumY);
            frame.targetX = sx;
            frame.targetY = sy;
            Widgets.move(frame.key, sx, sy);
            Qt.callLater(() => { frame.x = sx; frame.y = sy; });
        }
    }

    Loader {
        id: loader
        anchors.fill: parent
        active: frame.on || frame.appear > 0
        source: Qt.resolvedUrl(frame.modelData.file + ".qml")
        onLoaded: Qt.callLater(frame.place)
    }

    Rectangle {
        anchors { top: parent.top; right: parent.right; margins: -6 }
        width: 26
        height: 26
        radius: 13
        color: Theme.error_container
        scale: hover.hovered && !grab.drag.active ? 1 : 0
        Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack } }

        Text {
            anchors.centerIn: parent
            text: "close"
            font.family: "Material Symbols Rounded"
            font.pixelSize: 16
            color: Theme.on_error_container
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: Widgets.setOn(frame.key, false)
        }
    }
}
