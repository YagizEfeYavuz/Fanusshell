import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.theme

Item {
    id: root

    readonly property real radius: 40
    readonly property var entries: {
        DesktopEntries.applications.values; // liste dolunca yeniden hesapla
        const names = ["zen", "firefox", "kitty", "org.gnome.Nautilus", "code", "discord", "spotify", "steam", "obsidian", "vlc"];
        const found = [];
        for (const name of names) {
            const entry = DesktopEntries.heuristicLookup(name);
            if (entry && !found.some(e => e.id === entry.id))
                found.push(entry);
        }
        return found.slice(0, 8);
    }

    implicitWidth: grid.width + 28
    implicitHeight: grid.height + 28

    Grid {
        id: grid
        anchors.centerIn: parent
        columns: 4
        spacing: 10

        Repeater {
            model: root.entries

            Rectangle {
                id: app
                required property var modelData
                width: 52
                height: 52
                radius: area.containsMouse ? 18 : 26
                color: Theme.glassHigh
                scale: area.pressed ? 0.85 : area.containsMouse ? 1.1 : 1
                Behavior on radius { NumberAnimation { duration: 220; easing.type: Easing.OutBack } }
                Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack; easing.overshoot: 2.5 } }

                IconImage {
                    anchors.centerIn: parent
                    implicitSize: 32
                    source: Quickshell.iconPath(app.modelData.icon, true) || Quickshell.iconPath("application-x-executable")
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: app.modelData.execute()
                }
            }
        }
    }
}
