import QtQuick
import Quickshell.Services.Pipewire
import qs.theme

Page {
    id: page
    title: "Ses"

    readonly property var nodes: Pipewire.nodes.values.filter(n => n.audio !== null)
    readonly property var sinks: nodes.filter(n => !n.isStream && n.isSink)
    readonly property var sources: nodes.filter(n => !n.isStream && !n.isSink)
    readonly property var apps: nodes.filter(n => n.isStream && !n.isSink)

    // Ses düzeyi gibi özellikler ancak düğüm "izlenince" dolar.
    PwObjectTracker { objects: page.nodes }

    component Volume: MSlider {
        property var node
        value: node?.audio?.volume ?? 0
        icon: node?.audio?.muted ? "volume_off" : "volume_up"
        onMoved: v => { if (node?.audio) node.audio.volume = v; }
    }

    Card {
        Volume {
            label: "Hoparlör"
            node: Pipewire.defaultAudioSink
        }
        SettingRow {
            icon: "volume_off"
            title: "Sessize al"
            MSwitch {
                checked: Pipewire.defaultAudioSink?.audio?.muted ?? false
                onToggled: Pipewire.defaultAudioSink.audio.muted = !Pipewire.defaultAudioSink.audio.muted
            }
        }
        Repeater {
            model: page.sinks
            SettingRow {
                required property var modelData
                icon: "speaker"
                title: modelData.description || modelData.name
                active: Pipewire.defaultAudioSink === modelData
                onClicked: Pipewire.preferredDefaultAudioSink = modelData
            }
        }
    }

    Card {
        Volume {
            label: "Mikrofon"
            node: Pipewire.defaultAudioSource
            icon: Pipewire.defaultAudioSource?.audio?.muted ? "mic_off" : "mic"
        }
        SettingRow {
            icon: "mic_off"
            title: "Mikrofonu kapat"
            MSwitch {
                checked: Pipewire.defaultAudioSource?.audio?.muted ?? false
                onToggled: Pipewire.defaultAudioSource.audio.muted = !Pipewire.defaultAudioSource.audio.muted
            }
        }
        Repeater {
            model: page.sources
            SettingRow {
                required property var modelData
                icon: "mic"
                title: modelData.description || modelData.name
                active: Pipewire.defaultAudioSource === modelData
                onClicked: Pipewire.preferredDefaultAudioSource = modelData
            }
        }
    }

    Card {
        visible: page.apps.length > 0
        Repeater {
            model: page.apps
            Volume {
                required property var modelData
                node: modelData
                label: modelData.properties["application.name"] || modelData.name
            }
        }
    }
}
