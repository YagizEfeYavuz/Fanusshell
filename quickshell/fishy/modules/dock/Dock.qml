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

    // Sabit uygulamalar (.desktop adı); kurulu olmayanlar gösterilmez.
    readonly property var pinned: ["zen", "kitty", "org.gnome.Nautilus", "code", "discord", "spotify", "steam"]

    readonly property var items: {
        const windows = ToplevelManager.toplevels.values;
        const apps = DesktopEntries.applications.values; // liste dolunca yeniden hesapla
        const result = [];
        const find = entry => result.find(i => i.entry && entry && i.entry.id === entry.id);

        for (const name of pinned) {
            const entry = DesktopEntries.heuristicLookup(name);
            if (entry && !find(entry))
                result.push({ entry: entry, windows: [] });
        }
        for (const w of windows) {
            // Fishy'nin kendi pencereleri dock'a girmesin.
            if (w.appId === "org.quickshell")
                continue;
            const entry = DesktopEntries.heuristicLookup(w.appId);
            const item = find(entry) ?? result.find(i => i.appId === w.appId);
            if (item)
                item.windows.push(w);
            else
                result.push({ entry: entry, appId: w.appId, windows: [w] });
        }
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

            anchors { bottom: true }
            implicitWidth: card.width + 24
            implicitHeight: 92
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.namespace: "fishy:dock"

            mask: Region { item: window.shown ? zone : edge }

            property real progress: shown ? 1 : 0
            Behavior on progress {
                NumberAnimation {
                    duration: 240
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: [0.05, 0.7, 0.1, 1.0, 1, 1]
                }
            }

            Item {
                id: zone
                anchors.fill: parent
            }

            Item {
                id: edge
                width: parent.width
                height: 4
                anchors.bottom: parent.bottom
            }

            Item {
                anchors.fill: parent

                HoverHandler {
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
                    x: 12
                    y: 12 + (1 - window.progress) * 90
                    width: row.width + 20
                    height: 68
                    radius: 34
                    color: Theme.glass
                    border.width: 1
                    border.color: Theme.glassEdge
                    visible: window.progress > 0.001

                    Row {
                        id: row
                        anchors.centerIn: parent
                        spacing: 6

                        // İlk düğme: uygulama çekmecesi.
                        Rectangle {
                            width: 52
                            height: 52
                            radius: 20
                            color: Theme.primary

                            Text {
                                anchors.centerIn: parent
                                text: "apps"
                                font.family: "Material Symbols Rounded"
                                font.pixelSize: 28
                                color: Theme.on_primary
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Prefs.launcherOpen = true
                            }
                        }

                        Repeater {
                            model: root.items

                            Rectangle {
                                id: slot
                                required property var modelData
                                readonly property bool focused: modelData.windows.some(w => w.activated)

                                width: 52
                                height: 52
                                radius: focused ? 18 : 26
                                color: focused ? Theme.secondary_container : Theme.glassHigh
                                scale: area.containsMouse ? 1.1 : 1
                                Behavior on scale { SpringAnimation { spring: 5; damping: 0.35; epsilon: 0.001 } }
                                Behavior on radius { SpringAnimation { spring: 4; damping: 0.35; epsilon: 0.1 } }

                                SequentialAnimation {
                                    id: bounce
                                    NumberAnimation { target: icon; property: "anchors.verticalCenterOffset"; to: -10; duration: 160; easing.type: Easing.OutQuad }
                                    NumberAnimation { target: icon; property: "anchors.verticalCenterOffset"; to: 0; duration: 380; easing.type: Easing.OutBounce }
                                }

                                IconImage {
                                    id: icon
                                    anchors.centerIn: parent
                                    implicitSize: 32
                                    source: Quickshell.iconPath(slot.modelData.entry?.icon ?? slot.modelData.appId, true) || Quickshell.iconPath("application-x-executable")
                                }

                                // Açık uygulama göstergesi.
                                Rectangle {
                                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: -5 }
                                    visible: slot.modelData.windows.length > 0
                                    width: slot.focused ? 16 : 5
                                    Behavior on width { NumberAnimation { duration: 260; easing.type: Easing.OutBack } }
                                    height: 4
                                    radius: 2
                                    color: Theme.primary
                                }

                                MouseArea {
                                    id: area
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        bounce.restart();
                                        root.open(slot.modelData);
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
