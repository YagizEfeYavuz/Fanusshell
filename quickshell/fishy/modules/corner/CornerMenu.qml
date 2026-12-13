// Sağ alt köşe menüsü: imleci köşeye götürünce açılır, uzaklaşınca kapanır.
// "Uyanık tut" (ekran kilitlenmez/uyumaz) ve "Ayarlar".
//   qs ipc -c fishy call corner toggleAwake | isAwake | isOpen | settings
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.modules.powermenu

Scope {
    id: root

    property bool open: false

    function openSettings(): void {
        open = false;
        Prefs.settingsOpen = true;
    }

    IpcHandler {
        target: "corner"

        function toggleAwake(): void { Prefs.keepAwake = !Prefs.keepAwake; }
        function isAwake(): bool { return Prefs.keepAwake; }
        function isOpen(): bool { return root.open; }
        function settings(): void { root.openSettings(); }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: window
            required property var modelData
            screen: modelData

            anchors { bottom: true; right: true }
            implicitWidth: card.width + 24
            implicitHeight: card.height + 24
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Top // tam ekran pencerenin altında kalır
            WlrLayershell.namespace: "fishy:corner"

            // Kapalıyken yalnızca köşedeki 6x6 piksel fareyi yakalar;
            // geri kalanı alttaki pencereye geçer.
            mask: Region { item: root.open ? zone : corner }

            // Wayland idle-inhibit: açıkken hypridle zamanlayıcıları işlemez.
            IdleInhibitor {
                window: window
                enabled: Prefs.keepAwake
            }

            property real progress: root.open ? 1 : 0
            Behavior on progress {
                NumberAnimation {
                    duration: 220
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: [0.05, 0.7, 0.1, 1.0, 1, 1]
                }
            }

            Item {
                id: zone
                anchors.fill: parent

                HoverHandler {
                    id: hover
                    onHoveredChanged: {
                        if (hovered) {
                            closeTimer.stop();
                            root.open = true;
                        } else {
                            closeTimer.restart();
                        }
                    }
                }

                Timer {
                    id: closeTimer
                    interval: 350
                    onTriggered: root.open = false
                }

                Item {
                    id: corner
                    width: 6
                    height: 6
                    anchors { right: parent.right; bottom: parent.bottom }
                }

                Rectangle {
                    id: card
                    x: 12
                    y: 12 + (1 - window.progress) * 24
                    width: tiles.implicitWidth + 24
                    height: tiles.implicitHeight + 24
                    radius: 32
                    color: Theme.surface_container
                    border.width: 1
                    border.color: Theme.outline_variant
                    opacity: window.progress
                    visible: window.progress > 0.001

                    Row {
                        id: tiles
                        anchors.centerIn: parent
                        spacing: 10

                        PowerButton {
                            icon: "coffee"
                            label: Prefs.keepAwake ? "Uyanık: Açık" : "Uyanık tut"
                            selected: Prefs.keepAwake
                            onClicked: Prefs.keepAwake = !Prefs.keepAwake
                        }

                        PowerButton {
                            icon: "settings"
                            label: "Ayarlar"
                            onClicked: root.openSettings()
                        }
                    }
                }
            }
        }
    }
}
