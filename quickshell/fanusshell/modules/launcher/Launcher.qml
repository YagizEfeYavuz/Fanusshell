// Android uygulama çekmecesi tarzı başlatıcı.
//   qs ipc -c fanusshell call launcher toggle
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

    // Seçilen simge büyürken çekmece kısa bir an daha açık kalır.
    property bool launching: false
    Timer {
        id: closeSoon
        interval: 170
        onTriggered: Prefs.launcherOpen = false
    }
    Connections {
        target: Prefs
        function onLauncherOpenChanged() {
            closeSoon.stop();
            root.launching = false;
        }
    }

    function launch(entry) {
        if (!entry || launching)
            return;
        launching = true;
        closeSoon.restart();
        if (entry.runInTerminal)
            Quickshell.execDetached(["kitty", "-e", ...entry.command]);
        else
            entry.execute();
    }

    PanelWindow {
        id: window

        // Giriş yaylanarak, çıkış hızlanarak: tek eğri kapanışı bir anda olmuş gösteriyor.
        property real progress: 0
        readonly property bool wanted: Prefs.launcherOpen
        onWantedChanged: {
            if (wanted) {
                leaving.stop();
                entering.restart();
            } else {
                entering.stop();
                leaving.restart();
            }
        }

        NumberAnimation {
            id: entering
            target: window; property: "progress"; to: 1
            duration: 360; easing.type: Easing.OutBack; easing.overshoot: 0.8
        }
        SequentialAnimation {
            id: leaving
            PauseAnimation { duration: 0 }
            NumberAnimation { target: window; property: "progress"; to: 0; duration: 260; easing.type: Easing.InCubic }
        }

        visible: Prefs.launcherOpen || progress > 0.001
        color: "transparent"
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "fanusshell:launcher"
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
            y: (parent.height - height) / 2 + (1 - window.progress) * 90
            scale: 0.86 + 0.14 * window.progress
            transformOrigin: Item.Bottom
            width: 660
            height: Math.min(560, parent.height - 80)
            radius: 36
            color: Theme.glass
            border.width: 1
            border.color: Theme.glassEdge
            opacity: Math.min(1, window.progress * 1.4)

            MouseArea { anchors.fill: parent }

            Rectangle {
                id: searchBar
                anchors { top: parent.top; left: parent.left; right: parent.right; margins: 20 }
                height: 52
                radius: 26
                color: Theme.glassHigh
                // Arama çubuğu küçük bir haptan genişleyerek açılır.
                transform: Scale { origin.x: searchBar.width / 2; xScale: 0.3 + 0.7 * window.progress }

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
                    onAccepted: grid.currentItem?.fire()

                    Keys.onEscapePressed: Prefs.launcherOpen = false
                    Keys.onUpPressed: grid.moveCurrentIndexUp()
                    Keys.onDownPressed: grid.moveCurrentIndexDown()
                    Keys.onTabPressed: grid.moveCurrentIndexRight()
                    Keys.onBacktabPressed: grid.moveCurrentIndexLeft()
                }

                Text {
                    anchors { left: field.left; verticalCenter: parent.verticalCenter }
                    visible: field.text === ""
                    text: I18n.t("Uygulama ara", "Search apps")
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

                delegate: Item {
                    id: cell
                    required property var modelData
                    required property int index

                    width: grid.cellWidth
                    height: grid.cellHeight
                    z: burst > 0 ? 1 : 0

                    property real pop: 0   // açılışta ve aramada köşeden yayılan dalga
                    property real burst: 0 // başlatılırken büyüyüp kaybolur

                    function fire() {
                        if (root.launching)
                            return;
                        blast.restart();
                        root.launch(modelData);
                    }

                    SequentialAnimation {
                        id: reveal
                        PropertyAction { target: cell; property: "burst"; value: 0 }
                        PropertyAction { target: cell; property: "pop"; value: 0 }
                        PauseAnimation { duration: Math.min(cell.index % 5 + Math.floor(cell.index / 5), 8) * 34 }
                        NumberAnimation { target: cell; property: "pop"; to: 1; duration: 360; easing.type: Easing.OutBack; easing.overshoot: 2.2 }
                    }
                    NumberAnimation { id: blast; target: cell; property: "burst"; to: 1; duration: 260; easing.type: Easing.OutQuad }
                    Component.onCompleted: reveal.restart()
                    Connections {
                        target: Prefs
                        function onLauncherOpenChanged() { if (Prefs.launcherOpen) reveal.restart(); }
                    }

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
                        opacity: cell.pop * (1 - cell.burst)
                        scale: (0.5 + 0.5 * cell.pop) * (1 + 0.7 * cell.burst)
                        transform: Translate { y: (1 - cell.pop) * 26 }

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
                        onClicked: cell.fire()
                    }
                }
            }
        }
    }
}
