// Ses / parlaklık tuşlarına basınca sağ kenarda beliren gösterge.
// Ses, PipeWire'dan izlenir; parlaklık tuşları `qs ipc call osd brightness` çağırır.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import qs.theme
import qs.services

Scope {
    id: root

    property string kind: "volume"
    property real level: 0
    property bool muted: false
    property bool shown: false
    property int pulse: 0 // her tuş basışında gösterge hafifçe atar
    property bool ready: false // açılıştaki ilk değerler gösterilmesin

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool sinkMuted: sink?.audio?.muted ?? false

    function show(what, value, off) {
        // Hızlı ayarlar açıkken kaydırıcı zaten görünüyor.
        if (!ready || Prefs.panelVisible)
            return;
        kind = what;
        level = value;
        muted = off;
        shown = true;
        pulse++;
        hideTimer.restart();
    }

    onVolumeChanged: show("volume", volume, sinkMuted)
    onSinkMutedChanged: show("volume", volume, sinkMuted)
    onSinkChanged: { ready = false; readyTimer.restart(); }

    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }

    Timer {
        id: readyTimer
        interval: 1500
        running: true
        onTriggered: root.ready = true
    }

    Timer {
        id: hideTimer
        interval: 1500
        onTriggered: root.shown = false
    }

    IpcHandler {
        target: "osd"
        function brightness(): void { readBrightness.running = true; }
    }

    Process {
        id: readBrightness
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector {
            onStreamFinished: root.show("brightness", parseInt(text.split(",")[3]) / 100, false)
        }
    }

    PanelWindow {
        id: window

        property real progress: root.shown ? 1 : 0
        Behavior on progress {
            NumberAnimation {
                duration: 240
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.05, 0.7, 0.1, 1.0, 1, 1]
            }
        }

        visible: progress > 0.001
        anchors { right: true }
        implicitWidth: 84
        implicitHeight: 260
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "fanusshell:osd"
        mask: Region {} // tıklamalar alta geçer

        Rectangle {
            id: body

            Connections {
                target: root
                function onPulseChanged() { beat.restart(); }
            }
            SequentialAnimation {
                id: beat
                ParallelAnimation {
                    NumberAnimation { target: body; property: "scale"; to: 1.07; duration: 80; easing.type: Easing.OutQuad }
                    NumberAnimation { target: symbol; property: "scale"; to: 1.35; duration: 80 }
                }
                ParallelAnimation {
                    NumberAnimation { target: body; property: "scale"; to: 1; duration: 240; easing.type: Easing.OutBack }
                    NumberAnimation { target: symbol; property: "scale"; to: 1; duration: 280; easing.type: Easing.OutBack }
                }
            }

            x: 14 + (1 - window.progress) * 70
            anchors.verticalCenter: parent.verticalCenter
            width: 56
            height: 244
            radius: 28
            color: Theme.glass
            border.width: 1
            border.color: Theme.glassEdge
            opacity: window.progress

            Text {
                anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 14 }
                text: Math.round(root.level * 100)
                font.pixelSize: 13
                font.weight: Font.Medium
                color: Theme.on_surface
            }

            Rectangle {
                id: track
                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 8 }
                width: 40
                height: 196
                radius: 20
                color: Theme.glassHigh

                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    // En az bir daire kalsın ki ikon okunsun.
                    height: width + (parent.height - width) * Math.min(1, root.level)
                    radius: width / 2
                    color: root.muted ? Theme.outline : Theme.primary

                    Behavior on height { NumberAnimation { duration: 240; easing.type: Easing.OutBack; easing.overshoot: 2 } }
                }

                Text {
                    id: symbol
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 9 }
                    text: root.kind === "brightness" ? "brightness_6"
                        : root.muted ? "volume_off"
                        : root.level < 0.4 ? "volume_down" : "volume_up"
                    font.family: "Material Symbols Rounded"
                    font.pixelSize: 22
                    color: Theme.on_primary
                }
            }
        }
    }
}
