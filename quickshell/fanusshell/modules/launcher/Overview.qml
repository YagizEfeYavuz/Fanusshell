// Görev görünümü: 10 çalışma alanı ve pencere önizlemeleri.
//   qs ipc -c fanusshell call overview toggle
// Tıkla: git · sürükle: başka alana taşı · orta tık / çarpı: kapat · oklar, 1-0, Enter, Esc
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets
import qs.theme

Scope {
    id: root

    property bool open: false
    property int selected: 1

    function refresh() {
        Hyprland.refreshMonitors();
        Hyprland.refreshWorkspaces();
        Hyprland.refreshToplevels();
    }
    function show() {
        refresh();
        selected = Math.max(1, Math.min(10, Hyprland.focusedWorkspace?.id ?? 1));
        open = true;
    }
    // Katman klavyeyi bırakmadan gönderilen odak isteği yok sayılabiliyor.
    property string pending: ""
    function leaveFor(command) {
        pending = command;
        open = false;
        after.restart();
    }
    function go(ws) { leaveFor("hl.dsp.focus({ workspace = " + ws + " })"); }
    function selector(t) { return '"address:0x' + t.address + '"'; }
    function close(t) { Hyprland.dispatch("hl.dsp.window.close({ window = " + selector(t) + " })"); }
    function move(t, ws) {
        Hyprland.dispatch("hl.dsp.window.move({ window = " + selector(t) + ", workspace = " + ws + ", follow = false })");
    }

    IpcHandler {
        target: "overview"
        function toggle(): void { root.open ? root.open = false : root.show(); }
        function close(): void { root.open = false; }
    }

    // Pencere açılıp kapanınca / taşınınca yerleri tazele.
    Connections {
        target: Hyprland
        enabled: root.open
        function onRawEvent(event) {
            if (["openwindow", "closewindow", "movewindow", "movewindowv2", "changefloatingmode"].includes(event.name))
                settle.restart();
        }
    }
    Timer { id: settle; interval: 120; onTriggered: root.refresh() }
    Timer { id: after; interval: 90; onTriggered: Hyprland.dispatch(root.pending) }

    PanelWindow {
        id: window

        property real progress: root.open ? 1 : 0
        Behavior on progress { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }

        readonly property var monitor: Hyprland.focusedMonitor
        readonly property real gap: 14
        readonly property real cellWidth: Math.max(1, (width - 96 - 4 * gap) / 5)
        readonly property real cellHeight: width > 0 ? cellWidth * height / width : 1
        readonly property real ratio: width > 0 ? cellWidth / width : 0
        function cellX(i) { return (i % 5) * (cellWidth + gap); }
        function cellY(i) { return Math.floor(i / 5) * (cellHeight + gap); }
        function cellAt(x, y) {
            for (let i = 0; i < 10; i++)
                if (x >= cellX(i) && x <= cellX(i) + cellWidth && y >= cellY(i) && y <= cellY(i) + cellHeight)
                    return i + 1;
            return 0;
        }

        visible: root.open || progress > 0.001
        screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "fanusshell:overview"
        WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        Rectangle {
            anchors.fill: parent
            color: Qt.alpha(Theme.scrim, 0.45 * window.progress)

            MouseArea {
                anchors.fill: parent
                onClicked: root.open = false
            }
        }

        Item {
            id: board
            anchors.centerIn: parent
            width: 5 * window.cellWidth + 4 * window.gap
            height: 2 * window.cellHeight + window.gap
            opacity: window.progress
            scale: 0.9 + 0.1 * window.progress
            focus: true

            Keys.onPressed: event => {
                const n = root.selected;
                if (event.key === Qt.Key_Escape)
                    root.open = false;
                else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space)
                    root.go(n);
                else if (event.key === Qt.Key_Right || event.key === Qt.Key_Tab)
                    root.selected = n % 10 + 1;
                else if (event.key === Qt.Key_Left || event.key === Qt.Key_Backtab)
                    root.selected = (n + 8) % 10 + 1;
                else if (event.key === Qt.Key_Down || event.key === Qt.Key_Up)
                    root.selected = (n + 4) % 10 + 1;
                else if (event.key >= Qt.Key_0 && event.key <= Qt.Key_9)
                    root.go((event.key - Qt.Key_0) || 10);
                else
                    return;
                event.accepted = true;
            }

            Repeater {
                model: 10

                Rectangle {
                    id: cell
                    required property int index
                    readonly property int ws: index + 1

                    x: window.cellX(index)
                    y: window.cellY(index)
                    width: window.cellWidth
                    height: window.cellHeight
                    radius: 18
                    color: Theme.glass
                    border.width: root.selected === ws ? 3 : 1
                    border.color: root.selected === ws ? Theme.primary : Theme.glassEdge

                    Text {
                        anchors.centerIn: parent
                        text: cell.ws
                        font.pixelSize: 34
                        font.weight: Font.Light
                        color: Theme.on_surface
                        opacity: 0.35
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: root.selected = cell.ws
                        onClicked: root.go(cell.ws)
                    }
                }
            }

            Repeater {
                model: ScriptModel {
                    values: window.visible
                        ? Hyprland.toplevels.values.filter(t => (t.workspace?.id ?? 0) >= 1 && t.workspace.id <= 10)
                        : []
                }

                Item {
                    id: tile
                    required property var modelData
                    property bool moved: false
                    readonly property var geo: modelData.lastIpcObject
                    readonly property int cell: (modelData.workspace?.id ?? 1) - 1
                    readonly property real homeX: window.cellX(cell) + Math.max(0, Math.min(window.cellWidth - width,
                        ((geo?.at?.[0] ?? 0) - (window.monitor?.x ?? 0)) * window.ratio))
                    readonly property real homeY: window.cellY(cell) + Math.max(0, Math.min(window.cellHeight - height,
                        ((geo?.at?.[1] ?? 0) - (window.monitor?.y ?? 0)) * window.ratio))

                    function goHome() {
                        x = Qt.binding(() => homeX);
                        y = Qt.binding(() => homeY);
                    }

                    x: homeX
                    y: homeY
                    z: grab.drag.active ? 10 : 1
                    width: Math.max(24, Math.min(window.cellWidth, (geo?.size?.[0] ?? 0) * window.ratio))
                    height: Math.max(18, Math.min(window.cellHeight, (geo?.size?.[1] ?? 0) * window.ratio))
                    scale: grab.drag.active ? 1.06 : grab.containsMouse ? 1.03 : 1
                    Behavior on scale { NumberAnimation { duration: 140 } }

                    ClippingRectangle {
                        anchors { fill: parent; margins: 2 }
                        radius: 10
                        color: Theme.surface_container_high
                        border.width: 1
                        border.color: grab.containsMouse ? Theme.primary : Theme.glassEdge

                        ScreencopyView {
                            id: view
                            anchors.fill: parent
                            captureSource: window.visible ? tile.modelData.wayland : null
                            live: false
                        }

                        // Canlı kip hasar bekler: duran pencere hiç kare göndermez.
                        // Bunun yerine açıkken saniyede birkaç kare istenir.
                        Timer {
                            interval: view.hasContent ? 500 : 150
                            repeat: true
                            running: root.open && view.captureSource !== null
                            onTriggered: view.captureFrame()
                        }

                        Item {
                            readonly property string icon: Quickshell.iconPath(
                                DesktopEntries.heuristicLookup(tile.geo?.class ?? "")?.icon ?? "", true)

                            x: (parent.width - width) / 2
                            y: view.hasContent ? parent.height - height - 4 : (parent.height - height) / 2
                            width: Math.min(28, tile.height * 0.5)
                            height: width

                            IconImage {
                                anchors.fill: parent
                                visible: parent.icon !== ""
                                source: parent.icon
                            }
                            Text {
                                anchors.centerIn: parent
                                visible: parent.icon === ""
                                text: "web_asset"
                                font.family: "Material Symbols Rounded"
                                font.pixelSize: parent.width
                                color: Theme.on_surface
                            }
                        }
                    }

                    MouseArea {
                        id: grab
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                        drag.target: tile
                        drag.threshold: 8
                        onPressed: tile.moved = false
                        onPositionChanged: if (drag.active) tile.moved = true
                        onReleased: event => {
                            if (event.button === Qt.MiddleButton) {
                                root.close(tile.modelData);
                            } else if (!tile.moved) {
                                root.leaveFor("hl.dsp.focus({ window = " + root.selector(tile.modelData) + " })");
                            } else {
                                const ws = window.cellAt(tile.x + tile.width / 2, tile.y + tile.height / 2);
                                if (ws && ws !== tile.cell + 1)
                                    root.move(tile.modelData, ws);
                                tile.goHome();
                            }
                        }
                    }

                    Rectangle {
                        anchors { top: parent.top; right: parent.right; margins: -4 }
                        width: 20
                        height: 20
                        radius: 10
                        color: Theme.error_container
                        visible: (grab.containsMouse || shut.containsMouse) && !grab.drag.active

                        Text {
                            anchors.centerIn: parent
                            text: "close"
                            font.family: "Material Symbols Rounded"
                            font.pixelSize: 14
                            color: Theme.on_error_container
                        }

                        MouseArea {
                            id: shut
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: root.close(tile.modelData)
                        }
                    }
                }
            }
        }
    }
}
