import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import qs.theme
import qs.modules.settings
import qs.services

Item {
    implicitWidth: 264
    implicitHeight: column.height + 24

    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }

    Column {
        id: column
        x: 14
        y: 12
        width: parent.width - 28
        spacing: 6

        MSlider {
            readonly property var sink: Pipewire.defaultAudioSink
            label: I18n.t("Ses", "Volume")
            icon: sink?.audio?.muted ? "volume_off" : "volume_up"
            value: sink?.audio?.volume ?? 0
            onMoved: v => { if (sink?.audio) sink.audio.volume = v; }
        }

        MSlider {
            id: brightness
            label: I18n.t("Parlaklık", "Brightness")
            icon: "brightness_6"
            onMoved: v => {
                value = v;
                Quickshell.execDetached(["brightnessctl", "-q", "set", Math.max(1, Math.round(v * 100)) + "%"]);
            }

            Process {
                id: read
                command: ["brightnessctl", "-m"]
                stdout: StdioCollector { onStreamFinished: brightness.value = parseInt(text.split(",")[3]) / 100 }
            }
            // Tuşla değiştirilmiş olabilir; ara ara tazele.
            Timer {
                interval: 3000
                repeat: true
                running: true
                triggeredOnStart: true
                onTriggered: read.running = true
            }
        }
    }
}
