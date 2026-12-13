// Kısayol rehberi (Super+F1). Liste hypr/keybinds.lua ile elle eşleşir.
//   qs ipc -c fanusshell call keys toggle
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.theme
import qs.services

Scope {
    id: root

    property bool open: false

    readonly property var columns: [
        [
            { title: I18n.t("Uygulamalar", "Apps"), keys: [["Super", "Terminal"], ["Super W", I18n.t("Tarayıcı", "Browser")], ["Super E", I18n.t("Dosyalar", "Files")],
                ["Super C", I18n.t("Kod düzenleyici", "Code editor")], ["Super M", "Spotify"], ["Super D", "Discord"]] },
            { title: "Fanusshell", keys: [[I18n.t("Super Boşluk", "Super Space"), I18n.t("Uygulama ara", "Search apps")], ["Super Tab", I18n.t("Görev görünümü", "Task view")],
                ["Super A", I18n.t("Hızlı ayarlar", "Quick settings")], ["Super I", I18n.t("Ayarlar", "Settings")], ["Super V", I18n.t("Pano geçmişi", "Clipboard history")], ["Super F1", I18n.t("Bu rehber", "This guide")]] }
        ],
        [
            { title: I18n.t("Pencereler", "Windows"), keys: [["Super Q", I18n.t("Kapat", "Close")], ["Super F", I18n.t("Tam ekran", "Fullscreen")], ["Super Alt F", I18n.t("Ekranı kapla", "Maximize")],
                [I18n.t("Super Alt Boşluk", "Super Alt Space"), I18n.t("Yüzdür", "Float")], ["Super P", I18n.t("Sabitle", "Pin")], ["Super J", I18n.t("Bölme yönü", "Split direction")],
                [I18n.t("Super oklar", "Super arrows"), I18n.t("Odağı taşı", "Move focus")], [I18n.t("Super Shift oklar", "Super Shift arrows"), I18n.t("Pencereyi taşı", "Move window")]] },
            { title: I18n.t("Çalışma alanları", "Workspaces"), keys: [["Super 1-0", I18n.t("Alana git", "Go to workspace")], ["Super Alt 1-0", I18n.t("Pencereyi götür", "Send window there")], ["Super S", I18n.t("Gizli alan", "Scratch space")]] }
        ],
        [
            { title: I18n.t("Oturum", "Session"), keys: [["Super L", I18n.t("Kilitle", "Lock")], ["Super Shift L", I18n.t("Uyku", "Sleep")], ["Super Esc", I18n.t("Güç menüsü", "Power menu")]] },
            { title: I18n.t("Araçlar", "Tools"), keys: [["Super Shift S", I18n.t("Bölge görüntüsü", "Region screenshot")], ["Print", I18n.t("Ekran görüntüsü", "Screenshot")], ["Super Shift R", I18n.t("Bölge kaydı / durdur", "Record region / stop")], ["Super Alt R", I18n.t("Ekran kaydı / durdur", "Record screen / stop")], ["Super Shift W", I18n.t("Rastgele duvar kağıdı", "Random wallpaper")]] }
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
