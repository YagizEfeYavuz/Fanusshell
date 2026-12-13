// Alt dock: imleç alt kenarın ortasına gelince ya da çalışma alanı boşken görünür.
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets
import qs.theme
import qs.services

Scope {
    id: root

    readonly property var items: {
        const windows = ToplevelManager.toplevels.values;
        const apps = DesktopEntries.applications.values; // liste dolunca yeniden hesapla
        const result = [];
        const find = entry => result.find(i => i.entry && entry && i.entry.id === entry.id);

        // Sabit uygulamalar Ayarlar > Dock'tan seçilir.
        for (const entry of DockPins.apps)
            result.push({ entry: entry, windows: [] });
        for (const w of windows) {
            // Fanusshell'in kendi pencereleri dock'a girmesin.
            if (w.appId === "org.quickshell")
                continue;
            const entry = DesktopEntries.heuristicLookup(w.appId);
            const item = find(entry) ?? result.find(i => i.appId === w.appId);
            if (item)
                item.windows.push(w);
            else
                result.push({ entry: entry, appId: w.appId, windows: [w] });
        }
        // Anahtar, pencere açılıp kapandıkça simgelerin yeniden yaratılmamasını sağlar.
        for (const item of result)
            item.key = item.entry?.id ?? item.appId;
        return result;
    }

    function open(item) {
        if (item.windows.length === 0) {
            item.entry?.execute();
            return;
        }
        // Birden fazla pencere varsa sıradakine geç.
        const current = item.windows.findIndex(w => w.activated);
        item.windows[(current + 1) % item.windows.length].activate();
    }

    readonly property string launcherKey: "fanusshell:launcher"

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: window
            required property var modelData
            screen: modelData

            readonly property var workspace: Hyprland.monitorFor(modelData)?.activeWorkspace ?? null
            readonly property bool empty: (workspace?.toplevels.values.length ?? 0) === 0
            property bool hovering: false
            readonly property bool shown: hovering || (empty && !Prefs.launcherOpen)

            // Büyüme dalgası: imlecin son yatay yeri ve dalganın gücü (0..1).
            property real pointer: 0
            property real wave: hover.hovered ? 1 : 0
            Behavior on wave { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

            // Büyüme yokken simge merkezleri: dalga bunlara göre hesaplanır, titremez.
            function factor(index) {
                const restWidth = (root.items.length + 1) * 58 + 14;
                const center = (width - restWidth) / 2 + 36 + index * 58;
                const distance = Math.abs(pointer - center);
                return distance >= 140 ? 1 : 1 + wave * 0.45 * Math.pow(Math.cos(distance / 140 * Math.PI / 2), 2);
            }

            // Tam genişlik: dalga büyürken pencere yeniden boyutlanmasın.
            anchors { bottom: true; left: true; right: true }
            implicitHeight: 132
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.namespace: "fanusshell:dock"

            mask: Region { item: window.shown ? zone : edge }

            // Giriş yavaşlayarak gelir; çıkış önce simgeler çöker, sonra kart hızlanarak
            // iner. Tek eğri kullanılırsa çıkış bir anda yok olmuş gibi görünüyor.
            property real progress: 0
            onShownChanged: {
                if (shown) {
                    leaving.stop();
                    entering.restart();
                } else {
                    entering.stop();
                    leaving.restart();
                }
            }
            Component.onCompleted: if (shown) entering.start()

            NumberAnimation {
                id: entering
                target: window; property: "progress"; to: 1
                duration: 320; easing.type: Easing.OutBack; easing.overshoot: 0.9
            }
            SequentialAnimation {
                id: leaving
                PauseAnimation { duration: 120 }
                NumberAnimation {
                    target: window; property: "progress"; to: 0
                    duration: 360; easing.type: Easing.InCubic
                }
            }

            Item {
                id: zone
                x: card.x - 12
                width: card.width + 24
                height: hover.hovered ? 116 : 92 // büyüyen simgeler kartın üstüne taşar
                anchors.bottom: parent.bottom
            }

            Item {
                id: edge
                x: card.x - 12
                width: card.width + 24
                height: 4
                anchors.bottom: parent.bottom
            }

            Item {
                anchors.fill: parent

                HoverHandler {
                    id: hover
                    onPointChanged: if (hovered) window.pointer = point.position.x
                    onHoveredChanged: {
                        if (hovered) {
                            hideTimer.stop();
                            window.hovering = true;
                        } else {
                            hideTimer.restart();
                        }
                    }
                }

                Timer {
                    id: hideTimer
                    interval: 350
                    onTriggered: window.hovering = false
                }

                Rectangle {
                    id: card
                    x: (parent.width - width) / 2
                    y: parent.height - 80 + (1 - window.progress) * 100
                    width: row.width + 20
                    height: 68
                    radius: 34
                    color: Theme.glass
                    border.width: 1
                    border.color: Theme.glassEdge
                    visible: window.progress > 0.001
                    opacity: Math.min(1, window.progress * 1.6)
                    scale: 0.85 + 0.15 * window.progress
                    transformOrigin: Item.Bottom

                    Row {
                        id: row
                        anchors.centerIn: parent
                        height: 52
                        spacing: 6

                        Repeater {
                            // İlk öğe uygulama çekmecesi; gerisi uygulamalar.
                            model: ScriptModel { values: [root.launcherKey].concat(root.items.map(i => i.key)) }

                            Item {
                                id: slot
                                required property var modelData
                                required property int index

                                readonly property bool launcher: modelData === root.launcherKey
                                readonly property var app: root.items.find(i => i.key === modelData)
                                    ?? ({ entry: null, appId: "", windows: [] })
                                readonly property bool focused: app.windows.some(w => w.activated)
                                readonly property real grown: window.factor(index)
                                property real born: 0 // yeni eklenen simge yer açarak belirir
                                property real pop: 1  // dock açılırken sırayla zıplar
                                property real jump: 0
                                property bool launching: false

                                width: 52 * grown * born
                                height: 52
                                z: area.containsMouse ? 1 : 0

                                onAppChanged: if (app.windows.length > 0) launching = false

                                Component.onCompleted: appear.start()
                                NumberAnimation {
                                    id: appear
                                    target: slot; property: "born"; to: 1
                                    duration: 360; easing.type: Easing.OutBack; easing.overshoot: 1.6
                                }

                                Connections {
                                    target: window
                                    function onShownChanged() {
                                        if (window.shown) {
                                            sink.stop();
                                            reveal.restart();
                                        } else {
                                            reveal.stop();
                                            sink.restart();
                                        }
                                    }
                                }
                                // Kapanırken simgeler sağdan sola birer birer çöker.
                                SequentialAnimation {
                                    id: sink
                                    PauseAnimation { duration: Math.max(0, root.items.length - slot.index) * 22 }
                                    NumberAnimation {
                                        target: slot; property: "pop"; to: 0
                                        duration: 240; easing.type: Easing.InBack; easing.overshoot: 2
                                    }
                                }
                                SequentialAnimation {
                                    id: reveal
                                    PropertyAction { target: slot; property: "pop"; value: 0 }
                                    PauseAnimation { duration: slot.index * 30 }
                                    NumberAnimation {
                                        target: slot; property: "pop"; to: 1
                                        duration: 380; easing.type: Easing.OutBack; easing.overshoot: 2.2
                                    }
                                }

                                // Açılana kadar zıplar (en çok 8 sn); açıksa bir kez.
                                SequentialAnimation {
                                    running: slot.launching
                                    loops: Animation.Infinite
                                    alwaysRunToEnd: true
                                    NumberAnimation { target: slot; property: "jump"; to: 18; duration: 220; easing.type: Easing.OutQuad }
                                    NumberAnimation { target: slot; property: "jump"; to: 0; duration: 360; easing.type: Easing.OutBounce }
                                }
                                SequentialAnimation {
                                    id: once
                                    NumberAnimation { target: slot; property: "jump"; to: 12; duration: 160; easing.type: Easing.OutQuad }
                                    NumberAnimation { target: slot; property: "jump"; to: 0; duration: 340; easing.type: Easing.OutBounce }
                                }
                                Timer {
                                    interval: 8000
                                    running: slot.launching
                                    onTriggered: slot.launching = false
                                }

                                Rectangle {
                                    id: body
                                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom }
                                    width: 52
                                    height: 52
                                    radius: slot.launcher ? 20 : slot.focused ? 18 : 26
                                    color: slot.launcher ? Theme.primary
                                        : slot.focused ? Theme.secondary_container : Theme.glassHigh
                                    transformOrigin: Item.Bottom
                                    scale: slot.grown * slot.born * (0.4 + 0.6 * slot.pop) * (area.pressed ? 0.9 : 1)
                                    transform: Translate { y: (1 - slot.pop) * 34 - slot.jump }
                                    Behavior on radius { SpringAnimation { spring: 4; damping: 0.35; epsilon: 0.1 } }

                                    Text {
                                        anchors.centerIn: parent
                                        visible: slot.launcher
                                        text: "apps"
                                        font.family: "Material Symbols Rounded"
                                        font.pixelSize: 28
                                        color: Theme.on_primary
                                    }

                                    IconImage {
                                        anchors.centerIn: parent
                                        visible: !slot.launcher
                                        implicitSize: 32
                                        source: slot.launcher ? ""
                                            : Quickshell.iconPath(slot.app.entry?.icon ?? slot.app.appId, true)
                                                || Quickshell.iconPath("application-x-executable")
                                    }
                                }

                                // Açık uygulama göstergesi.
                                Rectangle {
                                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: -5 }
                                    width: slot.app.windows.length === 0 ? 0 : slot.focused ? 16 : 5
                                    Behavior on width { NumberAnimation { duration: 260; easing.type: Easing.OutBack } }
                                    height: 4
                                    radius: 2
                                    color: Theme.primary
                                }

                                // İmlecin üstündeki simgenin adı.
                                Rectangle {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    y: -52 * (slot.grown - 1) - 30 - slot.jump
                                    width: name.implicitWidth + 18
                                    height: 24
                                    radius: 12
                                    color: Theme.surface_container_highest
                                    scale: area.containsMouse ? 1 : 0
                                    visible: scale > 0.01
                                    Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack } }

                                    Text {
                                        id: name
                                        anchors.centerIn: parent
                                        textFormat: Text.PlainText
                                        text: slot.launcher ? I18n.t("Uygulamalar", "Apps") : slot.app.entry?.name ?? slot.app.appId
                                        font.pixelSize: 12
                                        color: Theme.on_surface
                                    }
                                }

                                MouseArea {
                                    id: area
                                    anchors { fill: parent; topMargin: -52 * (slot.grown - 1) }
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (slot.launcher) {
                                            Prefs.launcherOpen = true;
                                            return;
                                        }
                                        if (slot.app.windows.length === 0)
                                            slot.launching = true;
                                        else
                                            once.restart();
                                        root.open(slot.app);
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
