// Android uygulama çekmecesi tarzı başlatıcı.
//   qs ipc -c fishy call launcher toggle
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import qs.theme
import qs.services

Scope {
    id: root

    IpcHandler {
        target: "launcher"
        function toggle(): void {
            Prefs.clipboardOpen = false;
            Prefs.launcherOpen = !Prefs.launcherOpen;
        }
        function close(): void { Prefs.launcherOpen = false; }
        function search(text: string): void {
            Prefs.launcherOpen = true;
            field.text = text;
        }
    }

    function matches(query) {
        const q = query.trim().toLocaleLowerCase();
        const all = DesktopEntries.applications.values.filter(e => !e.noDisplay);
        const rank = e => e.name.toLocaleLowerCase().startsWith(q) ? 0 : 1;
        return all
            .filter(e => q === "" || [e.name, e.genericName, ...e.keywords]
                .some(t => (t ?? "").toLocaleLowerCase().includes(q)))
            .sort((a, b) => (q === "" ? 0 : rank(a) - rank(b)) || a.name.localeCompare(b.name));
    }

    function launch(entry) {
        if (!entry)
            return;
        Prefs.launcherOpen = false;
        if (entry.runInTerminal)
            Quickshell.execDetached(["kitty", "-e", ...entry.command]);
        else
            entry.execute();
    }

    PanelWindow {
        id: window

        property real progress: Prefs.launcherOpen ? 1 : 0
        Behavior on progress {
            NumberAnimation {
                duration: 260
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.05, 0.7, 0.1, 1.0, 1, 1]
            }
        }

        visible: Prefs.launcherOpen || progress > 0.001
        color: "transparent"
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "fishy:launcher"
        WlrLayershell.keyboardFocus: Prefs.launcherOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        onVisibleChanged: {
            if (visible) {
                field.forceActiveFocus();
                grid.currentIndex = 0;
            } else {
                field.text = "";
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: Prefs.launcherOpen = false
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: (parent.height - height) / 2 + (1 - window.progress) * 60
            width: 660
            height: Math.min(560, parent.height - 80)
            radius: 36
            color: Theme.glass
            border.width: 1
            border.color: Theme.glassEdge
            opacity: window.progress

            MouseArea { anchors.fill: parent }

            Rectangle {
                id: searchBar
                anchors { top: parent.top; left: parent.left; right: parent.right; margins: 20 }
                height: 52
                radius: 26
                color: Theme.glassHigh

                Text {
                    x: 18
                    anchors.verticalCenter: parent.verticalCenter
                    text: "search"
                    font.family: "Material Symbols Rounded"
                    font.pixelSize: 24
                    color: Theme.primary
                }

                TextInput {
                    id: field
                    anchors { fill: parent; leftMargin: 54; rightMargin: 20 }
                    verticalAlignment: TextInput.AlignVCenter
                    color: Theme.on_surface
                    font.pixelSize: 16
                    clip: true
                    onTextChanged: grid.currentIndex = 0
                    onAccepted: root.launch(grid.model[grid.currentIndex])

                    Keys.onEscapePressed: Prefs.launcherOpen = false
                    Keys.onUpPressed: grid.moveCurrentIndexUp()
                    Keys.onDownPressed: grid.moveCurrentIndexDown()
                    Keys.onTabPressed: grid.moveCurrentIndexRight()
                    Keys.onBacktabPressed: grid.moveCurrentIndexLeft()
                }

                Text {
                    anchors { left: field.left; verticalCenter: parent.verticalCenter }
                    visible: field.text === ""
                    text: "Uygulama ara"
                    font.pixelSize: 16
                    color: Theme.on_surface_variant
                }
            }

            GridView {
                id: grid
                anchors {
                    top: searchBar.bottom
                    topMargin: 12
                    bottom: parent.bottom
                    bottomMargin: 16
                    horizontalCenter: parent.horizontalCenter
                }
                width: 620
                cellWidth: 124
                cellHeight: 112
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: root.matches(field.text)
                highlightMoveDuration: 0

                // Açılışta ve her aramada simgeler sırayla yerine oturur.
                populate: Transition {
                    id: pop
                    SequentialAnimation {
                        PropertyAction { property: "opacity"; value: 0 }
                        PropertyAction { property: "scale"; value: 0.6 }
                        PauseAnimation { duration: Math.min(pop.ViewTransition.index, 20) * 14 }
                        ParallelAnimation {
                            NumberAnimation { property: "opacity"; to: 1; duration: 140 }
                            NumberAnimation { property: "scale"; to: 1; duration: 320; easing.type: Easing.OutBack; easing.overshoot: 2 }
                        }
                    }
                }

                delegate: Item {
                    id: cell
                    required property var modelData
                    required property int index

                    width: grid.cellWidth
                    height: grid.cellHeight

                    Rectangle {
                        anchors { fill: parent; margins: 4 }
                        radius: 24
                        color: Theme.secondary_container
                        opacity: grid.currentIndex === cell.index ? 1 : 0
                        scale: grid.currentIndex === cell.index ? 1 : 0.8
                        Behavior on opacity { NumberAnimation { duration: 140 } }
                        Behavior on scale { NumberAnimation { duration: 240; easing.type: Easing.OutBack; easing.overshoot: 2 } }
                    }

                    Column {
                        anchors.centerIn: parent
                        spacing: 8

                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 56
                            height: 56
                            radius: 28
                            color: Theme.glassHigh

                            IconImage {
                                anchors.centerIn: parent
                                implicitSize: 36
                                source: Quickshell.iconPath(cell.modelData.icon, true) || Quickshell.iconPath("application-x-executable")
                            }
                        }

                        Text {
                            width: grid.cellWidth - 16
                            horizontalAlignment: Text.AlignHCenter
                            elide: Text.ElideRight
                            text: cell.modelData.name
                            font.pixelSize: 12
                            color: Theme.on_surface
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onPositionChanged: grid.currentIndex = cell.index
                        onClicked: root.launch(cell.modelData)
                    }
                }
            }
        }
    }
}
