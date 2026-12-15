// Fanusshell ayarlar penceresi.
//   qs ipc -c fanusshell call settings toggle
//   qs ipc -c fanusshell call settings page network|bluetooth|audio|appearance|widgets|dock|power|about
import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.services

Scope {
    id: root

    readonly property var pages: [
        { id: "network", label: I18n.t("Ağ", "Network"), icon: "wifi" },
        { id: "bluetooth", label: "Bluetooth", icon: "bluetooth" },
        { id: "audio", label: I18n.t("Ses", "Sound"), icon: "volume_up" },
        { id: "appearance", label: I18n.t("Görünüm", "Appearance"), icon: "palette" },
        { id: "widgets", label: I18n.t("Widget'lar", "Widgets"), icon: "widgets" },
        { id: "dock", label: "Dock", icon: "dock_to_bottom" },
        { id: "power", label: I18n.t("Güç ve Ekran", "Power and display"), icon: "bolt" },
        { id: "about", label: I18n.t("Hakkında", "About"), icon: "info" }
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
            title: "Fanusshell Ayarlar" // rules.lua bu başlıkla ortalayıp yüzdürür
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

                Rectangle {
                    x: rail.x
                    // itemAt tek başına yenilenmez; count'a bağlanınca öğeler oluşunca güncellenir.
                    readonly property int current: Math.max(0, root.pages.findIndex(q => q.id === Prefs.settingsPage))
                    y: rail.y + (tabs.count > current ? tabs.itemAt(current).y : 0)
                    width: rail.width
                    height: 48
                    radius: 24
                    color: Theme.secondary_container
                    Behavior on y { NumberAnimation { duration: 340; easing.type: Easing.OutBack; easing.overshoot: 1.2 } }
                }

                Column {
                    id: rail
                    x: 16
                    y: 20
                    width: 190
                    spacing: 6

                    Text {
                        x: 12
                        bottomPadding: 14
                        text: I18n.t("Ayarlar", "Settings")
                        font.pixelSize: 20
                        color: Theme.on_surface
                    }

                    Repeater {
                        id: tabs
                        model: root.pages

                        Rectangle {
                            id: entry
                            required property var modelData
                            readonly property bool current: Prefs.settingsPage === modelData.id

                            width: rail.width
                            height: 48
                            radius: 24
                            color: !current && hover.containsMouse ? Theme.surface_container_high : "transparent"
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
                Component { id: widgetsPage; WidgetsPage {} }
                Component { id: dockPage; DockPage {} }
                Component { id: aboutPage; AboutPage {} }

                Loader {
                    id: pageLoader
                    transform: Translate { id: rise }
                    onLoaded: arrive.restart()

                    ParallelAnimation {
                        id: arrive
                        NumberAnimation { target: rise; property: "y"; from: 28; to: 0; duration: 320; easing.type: Easing.OutCubic }
                        NumberAnimation { target: pageLoader; property: "opacity"; from: 0; to: 1; duration: 240 }
                    }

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
                        widgets: widgetsPage,
                        dock: dockPage,
                        power: powerPage,
                        about: aboutPage
                    })[Prefs.settingsPage] ?? appearancePage
                }
            }
        }
    }
}
