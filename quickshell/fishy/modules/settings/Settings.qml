// Fishy ayarlar penceresi.
//   qs ipc -c fishy call settings toggle
//   qs ipc -c fishy call settings page network|bluetooth|audio|appearance|power
import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.services

Scope {
    id: root

    readonly property var pages: [
        { id: "network", label: "Ağ", icon: "wifi" },
        { id: "bluetooth", label: "Bluetooth", icon: "bluetooth" },
        { id: "audio", label: "Ses", icon: "volume_up" },
        { id: "appearance", label: "Görünüm", icon: "palette" },
        { id: "power", label: "Güç ve Ekran", icon: "bolt" }
    ]

    IpcHandler {
        target: "settings"

        function toggle(): void { Prefs.settingsOpen = !Prefs.settingsOpen; }
        function close(): void { Prefs.settingsOpen = false; }
        function page(name: string): void {
            Prefs.settingsPage = name;
            Prefs.settingsOpen = true;
        }
    }

    LazyLoader {
        active: Prefs.settingsOpen

        FloatingWindow {
            title: "Fishy Ayarlar" // rules.lua bu başlıkla ortalayıp yüzdürür
            implicitWidth: 900
            implicitHeight: 600
            color: Theme.window
            surfaceFormat.opaque: false // mat <-> cam arasında canlı geçiş için
            // Super+Q ile kapatılınca durum da kapansın.
            onClosed: Prefs.settingsOpen = false

            // Shortcut bileşeni kapanışta Qt içinde çökebiliyor; Keys yeterli.
            // İçerik bu öğenin içinde: Esc her alt öğeden buraya ulaşır.
            Item {
                anchors.fill: parent
                focus: true
                Keys.onEscapePressed: Prefs.settingsOpen = false

                Column {
                    id: rail
                    x: 16
                    y: 20
                    width: 190
                    spacing: 6

                    Text {
                        x: 12
                        bottomPadding: 14
                        text: "Ayarlar"
                        font.pixelSize: 20
                        color: Theme.on_surface
                    }

                    Repeater {
                        model: root.pages

                        Rectangle {
                            id: entry
                            required property var modelData
                            readonly property bool current: Prefs.settingsPage === modelData.id

                            width: rail.width
                            height: 48
                            radius: 24
                            color: current ? Theme.secondary_container
                                : hover.containsMouse ? Theme.surface_container_high : "transparent"
                            Behavior on color { ColorAnimation { duration: 120 } }

                            Row {
                                x: 16
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 12

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: entry.modelData.icon
                                    font.family: "Material Symbols Rounded"
                                    font.pixelSize: 22
                                    color: entry.current ? Theme.on_secondary_container : Theme.on_surface_variant
                                }

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: entry.modelData.label
                                    font.pixelSize: 14
                                    color: entry.current ? Theme.on_secondary_container : Theme.on_surface
                                }
                            }

                            MouseArea {
                                id: hover
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Prefs.settingsPage = entry.modelData.id
                            }
                        }
                    }
                }

                Component { id: networkPage; NetworkPage {} }
                Component { id: bluetoothPage; BluetoothPage {} }
                Component { id: audioPage; AudioPage {} }
                Component { id: appearancePage; AppearancePage {} }
                Component { id: powerPage; PowerPage {} }

                Loader {
                    anchors {
                        left: rail.right
                        leftMargin: 20
                        right: parent.right
                        rightMargin: 20
                        top: parent.top
                        topMargin: 18
                        bottom: parent.bottom
                    }
                    sourceComponent: ({
                        network: networkPage,
                        bluetooth: bluetoothPage,
                        audio: audioPage,
                        appearance: appearancePage,
                        power: powerPage
                    })[Prefs.settingsPage] ?? appearancePage
                }
            }
        }
    }
}
