// Kısayol rehberi (Super+F1). Liste hypr/keybinds.lua ile elle eşleşir.
//   qs ipc -c fanusshell call keys toggle
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.theme

Scope {
    id: root

    property bool open: false

    readonly property var columns: [
        [
            { title: "Uygulamalar", keys: [["Super", "Terminal"], ["Super W", "Tarayıcı"], ["Super E", "Dosyalar"],
                ["Super C", "Kod düzenleyici"], ["Super M", "Spotify"], ["Super D", "Discord"]] },
            { title: "Fanusshell", keys: [["Super Boşluk", "Uygulama ara"], ["Super Tab", "Görev görünümü"],
                ["Super A", "Hızlı ayarlar"], ["Super I", "Ayarlar"], ["Super V", "Pano geçmişi"], ["Super F1", "Bu rehber"]] }
        ],
        [
            { title: "Pencereler", keys: [["Super Q", "Kapat"], ["Super F", "Tam ekran"], ["Super Alt F", "Ekranı kapla"],
                ["Super Alt Boşluk", "Yüzdür"], ["Super P", "Sabitle"], ["Super J", "Bölme yönü"],
                ["Super oklar", "Odağı taşı"], ["Super Shift oklar", "Pencereyi taşı"]] },
            { title: "Çalışma alanları", keys: [["Super 1-0", "Alana git"], ["Super Alt 1-0", "Pencereyi götür"], ["Super S", "Gizli alan"]] }
        ],
        [
            { title: "Oturum", keys: [["Super L", "Kilitle"], ["Super Shift L", "Uyku"], ["Super Esc", "Güç menüsü"]] },
            { title: "Araçlar", keys: [["Super Shift S", "Bölge görüntüsü"], ["Print", "Ekran görüntüsü"], ["Super Shift W", "Rastgele duvar kağıdı"]] }
        ]
    ]

    IpcHandler {
        target: "keys"
        function toggle(): void { root.open = !root.open; }
        function close(): void { root.open = false; }
    }

    PanelWindow {
        id: window

        property real progress: root.open ? 1 : 0
        Behavior on progress { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

        visible: root.open || progress > 0.001
        screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "fanusshell:keys"
        WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        MouseArea {
            anchors.fill: parent
            onClicked: root.open = false
        }

        Rectangle {
            anchors.centerIn: parent
            width: row.width + 48
            height: row.height + 48
            radius: 36
            color: Theme.glass
            border.width: 1
            border.color: Theme.glassEdge
            opacity: window.progress
            scale: 0.94 + 0.06 * window.progress
            focus: true
            Keys.onEscapePressed: root.open = false

            MouseArea { anchors.fill: parent }

            Row {
                id: row
                anchors.centerIn: parent
                spacing: 28

                Repeater {
                    model: root.columns

                    Column {
                        id: column
                        required property var modelData
                        spacing: 16

                        Repeater {
                            model: column.modelData

                            Column {
                                id: group
                                required property var modelData
                                spacing: 6

                                Text {
                                    text: group.modelData.title
                                    font.pixelSize: 15
                                    font.weight: Font.Medium
                                    color: Theme.primary
                                }

                                Repeater {
                                    model: group.modelData.keys

                                    Row {
                                        id: line
                                        required property var modelData
                                        spacing: 10

                                        Rectangle {
                                            width: 138
                                            height: 24
                                            radius: 8
                                            color: Theme.glassHigh

                                            Text {
                                                anchors.centerIn: parent
                                                text: line.modelData[0]
                                                font.pixelSize: 12
                                                color: Theme.on_surface
                                            }
                                        }

                                        Text {
                                            width: 148
                                            height: 24
                                            verticalAlignment: Text.AlignVCenter
                                            text: line.modelData[1]
                                            font.pixelSize: 12
                                            color: Theme.on_surface_variant
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
