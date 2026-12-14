// Android tarzı hızlı ayarlar paneli.
// Sağ alt köşeye gidince açılır (uzaklaşınca kapanır); Super+A ile sabitlenir.
//   qs ipc -c fanusshell call corner toggle | toggleAwake | isAwake | isOpen | settings
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Networking
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import qs.theme
import qs.services
import qs.modules.settings
import qs.modules.notifications

Scope {
    id: root

    property bool hovering: false
    readonly property bool open: hovering || Prefs.panelPinned
    onOpenChanged: {
        Prefs.panelVisible = open;
        if (!open) {
            tray.reset();
            scroller.contentY = 0;
        }
        // Terminalden ya da kısayolla değişmiş olabilir.
        if (open) {
            NightLight.refresh();
            Recorder.refresh();
        }
    }

    function openSettings(): void {
        hovering = false;
        Prefs.panelPinned = false;
        Prefs.settingsOpen = true;
    }

    IpcHandler {
        target: "corner"

        function toggle(): void { Prefs.panelPinned = !Prefs.panelPinned; }
        function toggleAwake(): void { Prefs.keepAwake = !Prefs.keepAwake; }
        function isAwake(): bool { return Prefs.keepAwake; }
        function isOpen(): bool { return root.open; }
        function settings(): void { root.openSettings(); }
    }

    PanelWindow {
        id: window

        // Tuşla açılınca odaklanmış ekranda göster.
        screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]

        anchors { top: true; bottom: true; right: true }
        implicitWidth: 404
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "fanusshell:quick"
        WlrLayershell.keyboardFocus: Prefs.panelPinned ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

        // Kapalıyken yalnızca köşedeki 6x6 piksel fareyi yakalar.
        mask: Region { item: root.open ? zone : corner }

        IdleInhibitor {
            window: window
            enabled: Prefs.keepAwake
        }

        property real progress: root.open ? 1 : 0
        Behavior on progress {
            NumberAnimation {
                duration: 280
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.05, 0.7, 0.1, 1.0, 1, 1]
            }
        }

        Item {
            id: corner
            width: 6
            height: 6
            anchors { right: parent.right; bottom: parent.bottom }
        }

        // Kartın çevresi (kenar boşluğu dahil): farenin "içeride" sayıldığı alan.
        Item {
            id: zone
            anchors { right: parent.right; bottom: parent.bottom }
            width: card.width + 24
            height: card.height + 24
        }

        Item {
            anchors.fill: parent

            HoverHandler {
                onHoveredChanged: {
                    if (hovered) {
                        closeTimer.stop();
                        root.hovering = true;
                    } else {
                        closeTimer.restart();
                    }
                }
            }

            Timer {
                id: closeTimer
                interval: 400
                onTriggered: root.hovering = false
            }

            // Shortcut bileşeni kapanışta Qt içinde çökebiliyor; Keys yeterli.
            focus: true
            Keys.onEscapePressed: Prefs.panelPinned = false

            Rectangle {
                id: card

                x: parent.width - width - 12 + (1 - window.progress) * 60
                anchors { bottom: parent.bottom; bottomMargin: 12 }
                width: 380
                height: Math.min(content.height + 32, window.height - 24)
                radius: 36
                color: Theme.glass
                border.width: 1
                border.color: Theme.glassEdge
                opacity: window.progress
                visible: window.progress > 0.001

                // İçerik ekrana sığmazsa (küçük ekran + açık tepsi menüsü) kart kaydırılır.
                Flickable {
                    id: scroller
                    anchors.fill: parent
                    contentHeight: content.height + 32
                    interactive: contentHeight > height + 0.5
                    clip: interactive
                    boundsBehavior: Flickable.StopAtBounds
                    onContentHeightChanged: returnToBounds()
                    onHeightChanged: returnToBounds()

                    Column {
                        id: content
                        x: 16
                        y: 16
                        width: card.width - 32
                        spacing: 10

                        SystemClock {
                            id: clock
                            precision: SystemClock.Minutes
                        }

                        Item {
                            width: parent.width
                            height: 38

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                x: 4
                                text: Qt.formatDateTime(clock.date, "HH:mm")
                                font.pixelSize: 28
                                color: Theme.on_surface
                            }

                            Text {
                                anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
                                text: clock.date.toLocaleDateString(I18n.locale, I18n.dayFormat)
                                font.pixelSize: 13
                                color: Theme.on_surface_variant
                            }
                        }

                        Grid {
                            id: tiles
                            columns: 2
                            spacing: 8
                            readonly property real tileWidth: (content.width - spacing) / 2

                            QuickTile {
                                transform: Translate { x: (1 - window.progress) * 40 }
                                readonly property var current: Networking.devices.values
                                    .find(d => d.type === DeviceType.Wifi)?.networks.values.find(n => n.connected)
                                width: tiles.tileWidth
                                effect: "wifi"
                                live: root.open
                                icon: Networking.wifiEnabled ? "wifi" : "wifi_off"
                                label: "Wi-Fi"
                                detail: !Networking.wifiEnabled ? I18n.t("Kapalı", "Off") : current?.name ?? I18n.t("Açık", "On")
                                active: Networking.wifiEnabled
                                onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
                            }

                            QuickTile {
                                transform: Translate { x: (1 - window.progress) * 76 }
                                readonly property var adapter: Bluetooth.defaultAdapter
                                readonly property var device: Bluetooth.devices.values.find(d => d.connected)
                                width: tiles.tileWidth
                                effect: "bluetooth"
                                live: root.open
                                icon: adapter?.enabled ? "bluetooth" : "bluetooth_disabled"
                                label: "Bluetooth"
                                detail: !adapter?.enabled ? I18n.t("Kapalı", "Off") : device?.name ?? I18n.t("Açık", "On")
                                active: adapter?.enabled ?? false
                                onClicked: if (adapter) adapter.enabled = !adapter.enabled
                            }

                            QuickTile {
                                transform: Translate { x: (1 - window.progress) * 112 }
                                width: tiles.tileWidth
                                effect: "coffee"
                                live: root.open
                                icon: "coffee"
                                label: I18n.t("Uyanık tut", "Keep awake")
                                detail: Prefs.keepAwake ? I18n.t("Açık", "On") : I18n.t("Kapalı", "Off")
                                active: Prefs.keepAwake
                                onClicked: Prefs.keepAwake = !Prefs.keepAwake
                            }

                            QuickTile {
                                transform: Translate { x: (1 - window.progress) * 148 }
                                width: tiles.tileWidth
                                effect: "dnd"
                                live: root.open
                                icon: Notifs.dnd ? "do_not_disturb_on" : "notifications"
                                label: I18n.t("Rahatsız etme", "Do not disturb")
                                detail: Notifs.dnd ? I18n.t("Açık", "On") : I18n.t("Kapalı", "Off")
                                active: Notifs.dnd
                                onClicked: Notifs.dnd = !Notifs.dnd
                            }

                            QuickTile {
                                transform: Translate { x: (1 - window.progress) * 184 }
                                visible: NightLight.available
                                width: tiles.tileWidth
                                live: root.open
                                icon: "bedtime"
                                label: I18n.t("Gece ışığı", "Night light")
                                detail: NightLight.on ? I18n.t("Açık", "On") : I18n.t("Kapalı", "Off")
                                active: NightLight.on
                                onClicked: NightLight.toggle()
                            }

                            QuickTile {
                                transform: Translate { x: (1 - window.progress) * 220 }
                                width: tiles.tileWidth
                                live: root.open
                                icon: Recorder.active ? "stop_circle" : "screen_record"
                                label: I18n.t("Ekran kaydı", "Screen recording")
                                detail: Recorder.active ? I18n.t("Sürüyor — durdur", "Recording — stop") : I18n.t("Kapalı", "Off")
                                active: Recorder.active
                                onClicked: {
                                    // Panel kayda girmesin.
                                    root.hovering = false;
                                    Prefs.panelPinned = false;
                                    Recorder.toggle();
                                }
                            }
                        }

                        PwObjectTracker { objects: [Pipewire.defaultAudioSink] }

                        MSlider {
                            readonly property var sink: Pipewire.defaultAudioSink
                            label: I18n.t("Ses", "Volume")
                            icon: sink?.audio?.muted ? "volume_off" : value < 0.01 ? "volume_mute"
                                : value < 0.5 ? "volume_down" : "volume_up"
                            value: sink?.audio?.volume ?? 0
                            onMoved: v => { if (sink?.audio) sink.audio.volume = v; }
                        }

                        MSlider {
                            id: brightness
                            label: I18n.t("Parlaklık", "Brightness")
                            icon: value < 0.34 ? "brightness_5" : value < 0.67 ? "brightness_6" : "brightness_7"
                            onMoved: v => {
                                value = v;
                                Quickshell.execDetached(["brightnessctl", "-q", "set", Math.max(1, Math.round(v * 100)) + "%"]);
                            }

                            // Her açılışta güncel değeri oku (tuşla değişmiş olabilir).
                            Process {
                                id: readBrightness
                                command: ["brightnessctl", "-m"]
                                running: true
                                stdout: StdioCollector { onStreamFinished: brightness.value = parseInt(text.split(",")[3]) / 100 }
                            }

                            // Panel açıkken tuşla yapılan değişiklik de akarak görünsün.
                            Timer {
                                interval: 700
                                repeat: true
                                running: root.open
                                onTriggered: readBrightness.running = true
                            }

                            Connections {
                                target: root
                                function onOpenChanged() { if (root.open) readBrightness.running = true; }
                            }
                        }

                        TrayStrip {
                            id: tray
                            width: parent.width
                            onActivated: {
                                root.hovering = false;
                                Prefs.panelPinned = false;
                            }
                        }

                        // Medya oynatıcı: çalan (yoksa ilk) oynatıcı.
                        Rectangle {
                            id: media
                            readonly property var player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null
                            visible: player !== null && (player.trackTitle ?? "") !== ""
                            width: parent.width
                            height: 76
                            radius: 26
                            color: Theme.secondary_container

                            Rectangle {
                                id: art
                                x: 10
                                anchors.verticalCenter: parent.verticalCenter
                                width: 56
                                height: 56
                                radius: 16
                                color: Theme.glassHigh
                                clip: true

                                Image {
                                    anchors.fill: parent
                                    source: media.player?.trackArtUrl ?? ""
                                    fillMode: Image.PreserveAspectCrop
                                    asynchronous: true
                                    sourceSize.width: 112
                                }
                            }

                            Column {
                                anchors { left: art.right; leftMargin: 10; right: controls.left; rightMargin: 4; verticalCenter: parent.verticalCenter }

                                Text {
                                    width: parent.width
                                    elide: Text.ElideRight
                                    text: media.player?.trackTitle ?? ""
                                    textFormat: Text.PlainText
                                    font.pixelSize: 13
                                    font.weight: Font.Medium
                                    color: Theme.on_secondary_container
                                }

                                Text {
                                    width: parent.width
                                    elide: Text.ElideRight
                                    text: media.player?.trackArtist ?? ""
                                    textFormat: Text.PlainText
                                    font.pixelSize: 11
                                    color: Theme.on_surface_variant
                                }
                            }

                            Row {
                                id: controls
                                anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                                spacing: 2

                                Repeater {
                                    model: ["skip_previous", "play", "skip_next"]

                                    Text {
                                        id: control
                                        required property string modelData
                                        width: 30
                                        horizontalAlignment: Text.AlignHCenter
                                        text: modelData !== "play" ? modelData : media.player?.isPlaying ? "pause" : "play_arrow"
                                        font.family: "Material Symbols Rounded"
                                        font.pixelSize: 28
                                        color: Theme.on_secondary_container
                                        Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack; easing.overshoot: 3 } }

                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onPressed: control.scale = 0.7
                                            onReleased: control.scale = 1
                                            onCanceled: control.scale = 1
                                            onClicked: {
                                                const p = media.player;
                                                if (control.modelData === "play")
                                                    p.togglePlaying();
                                                else if (control.modelData === "skip_next")
                                                    p.next();
                                                else
                                                    p.previous();
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        Item {
                            width: parent.width
                            height: 20
                            visible: Notifs.list.length > 0

                            Text {
                                x: 4
                                text: I18n.t("Bildirimler", "Notifications")
                                font.pixelSize: 12
                                color: Theme.on_surface_variant
                            }

                            Text {
                                anchors { right: parent.right; rightMargin: 4 }
                                text: I18n.t("Temizle", "Clear")
                                font.pixelSize: 12
                                color: Theme.primary

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        // Kartlar sırayla kayıp gitsin, sonra hepsi silinsin.
                                        for (let i = 0; i < notes.count; i++)
                                            notes.itemAtIndex(i)?.leave(i * 70);
                                        wipe.interval = Math.min(notes.count, 4) * 70 + 480;
                                        wipe.restart();
                                    }
                                }
                            }
                        }

                        Timer {
                            id: wipe
                            onTriggered: Notifs.clear()
                        }

                        ListView {
                            id: notes
                            width: parent.width
                            // Alçak ekranda tepsi bölümüne yer açmak için liste kısalır.
                            height: Math.min(contentHeight, tray.visible && window.height < 850 ? 76 : 150)
                            // Son kart silinirken liste hemen gizlenirse kayma görünmüyor.
                            visible: height > 0.5
                            clip: true
                            spacing: 6
                            boundsBehavior: Flickable.StopAtBounds
                            // ScriptModel: biri silinince diğerleri yeniden yaratılmaz, kayar.
                            model: ScriptModel { values: Notifs.list.slice().reverse() }
                            Behavior on height {
                                SequentialAnimation {
                                    PauseAnimation { duration: notes.count === 0 ? 260 : 0 }
                                    NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
                                }
                            }
                            remove: Transition {
                                NumberAnimation { property: "x"; to: notes.width; duration: 260; easing.type: Easing.InCubic }
                                NumberAnimation { property: "opacity"; to: 0; duration: 260 }
                            }
                            displaced: Transition {
                                NumberAnimation { property: "y"; duration: 220; easing.type: Easing.OutCubic }
                                NumberAnimation { property: "opacity"; to: 1; duration: 160 }
                            }

                            delegate: NotificationCard {
                                required property var modelData
                                notification: modelData
                                width: notes.width
                                onActivated: modelData.dismiss()
                            }
                        }

                        Row {
                            width: parent.width
                            spacing: 8
                            layoutDirection: Qt.RightToLeft

                            Chip {
                                icon: "power_settings_new"
                                text: I18n.t("Güç", "Power")
                                filled: true
                                onClicked: {
                                    root.hovering = false;
                                    Prefs.panelPinned = false;
                                    Quickshell.execDetached(["qs", "ipc", "-c", "fanusshell", "call", "powermenu", "open"]);
                                }
                            }

                            Chip {
                                icon: "settings"
                                text: I18n.t("Ayarlar", "Settings")
                                onClicked: root.openSettings()
                            }
                        }
                    }
                }
            }
        }
    }
}
