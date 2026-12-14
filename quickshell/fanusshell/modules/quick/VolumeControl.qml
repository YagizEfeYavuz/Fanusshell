// Ses kaydırıcısı ve yanındaki düğmeyle açılan çıkış (hoparlör/kulaklık) listesi.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.theme
import qs.services
import qs.modules.settings

Column {
    id: control

    property var sinks: Pipewire.nodes.values.filter(n => n.audio !== null && !n.isStream && n.isSink)
    property var current: Pipewire.defaultAudioSink
    property var pick: node => Pipewire.preferredDefaultAudioSink = node
    property bool open: false

    function choose(node): void {
        pick(node);
        open = false;
    }

    spacing: 6

    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }

    Item {
        width: parent.width
        height: slider.height

        MSlider {
            id: slider
            readonly property var sink: Pipewire.defaultAudioSink
            width: parent.width - 42
            label: I18n.t("Ses", "Volume")
            icon: sink?.audio?.muted ? "volume_off" : value < 0.01 ? "volume_mute"
                : value < 0.5 ? "volume_down" : "volume_up"
            value: sink?.audio?.volume ?? 0
            onMoved: v => { if (sink?.audio) sink.audio.volume = v; }
        }

        // Kaydırıcının çubuğuyla aynı hizada.
        Rectangle {
            anchors.right: parent.right
            y: 24
            width: 34
            height: 34
            radius: control.open ? 12 : 17
            color: control.open ? Theme.primary : Theme.glassHigh
            scale: toggle.pressed ? 0.88 : 1
            Behavior on radius { SpringAnimation { spring: 4; damping: 0.35; epsilon: 0.1 } }
            Behavior on color { ColorAnimation { duration: 150 } }
            Behavior on scale { SpringAnimation { spring: 5; damping: 0.4; epsilon: 0.001 } }

            Text {
                anchors.centerIn: parent
                text: "speaker_group"
                font.family: "Material Symbols Rounded"
                font.pixelSize: 19
                color: control.open ? Theme.on_primary : Theme.on_surface
            }

            MouseArea {
                id: toggle
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: control.open = !control.open
            }
        }
    }

    Rectangle {
        visible: control.open
        width: parent.width
        height: list.height + 12
        radius: 22
        color: Theme.glassHigh

        Column {
            id: list
            x: 6
            y: 6
            width: parent.width - 12

            Repeater {
                model: ScriptModel { values: control.sinks }

                Rectangle {
                    id: row
                    required property var modelData
                    readonly property bool selected: control.current === modelData
                    width: list.width
                    height: 32
                    radius: 16
                    color: selected ? Theme.secondary_container
                        : area.containsMouse ? Theme.surface_container_highest : "transparent"

                    Text {
                        id: mark
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        width: 18
                        text: row.selected ? "check" : ""
                        font.family: "Material Symbols Rounded"
                        font.pixelSize: 17
                        color: Theme.on_secondary_container
                    }

                    Text {
                        anchors { left: mark.right; leftMargin: 6; right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        text: row.modelData?.description || row.modelData?.name || ""
                        font.pixelSize: 13
                        color: row.selected ? Theme.on_secondary_container : Theme.on_surface
                    }

                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: control.choose(row.modelData)
                    }
                }
            }
        }
    }
}
