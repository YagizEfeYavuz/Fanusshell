// Dock'a uygulama ekleme, çıkarma ve sıralama.
import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.theme
import qs.services

Page {
    id: page
    title: "Dock"

    readonly property bool full: DockPins.apps.length >= DockPins.limit
    readonly property var others: {
        const q = search.text.trim().toLocaleLowerCase();
        const pinned = DockPins.apps.map(e => e.id);
        return DesktopEntries.applications.values
            .filter(e => !e.noDisplay && !pinned.includes(e.id)
                && (q === "" || [e.name, e.genericName].some(t => (t ?? "").toLocaleLowerCase().includes(q))))
            .sort((a, b) => a.name.localeCompare(b.name));
    }

    component AppIcon: IconImage {
        property var entry
        implicitSize: 28
        source: Quickshell.iconPath(entry.icon, true) || Quickshell.iconPath("application-x-executable")
    }

    component SmallButton: Rectangle {
        id: button
        property string icon
        property bool usable: true
        signal clicked

        width: 32
        height: 32
        radius: area.pressed ? 10 : 16
        opacity: usable ? 1 : 0.3
        color: area.containsMouse && usable ? Theme.surface_container_highest : "transparent"
        Behavior on radius { NumberAnimation { duration: 160; easing.type: Easing.OutBack } }

        Text {
            anchors.centerIn: parent
            text: button.icon
            font.family: "Material Symbols Rounded"
            font.pixelSize: 20
            color: Theme.on_surface
        }

        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: button.usable ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: if (button.usable) button.clicked()
        }
    }

    Text {
        width: parent.width
        wrapMode: Text.WordWrap
        text: page.full ? I18n.t("Dock dolu: yeni uygulama eklemek için birini çıkar.", "The dock is full: remove an app to add another.")
            : I18n.t("Sabitlenen uygulamalar dock'ta bu sırayla durur. Açık uygulamalar ayrıca görünür.", "Pinned apps sit in the dock in this order. Running apps also appear.")
        font.pixelSize: 13
        color: Theme.on_surface_variant
    }

    Card {
        Text {
            visible: DockPins.apps.length === 0
            x: 14
            height: 40
            verticalAlignment: Text.AlignVCenter
            text: I18n.t("Sabit uygulama yok. Aşağıdan ekle.", "No pinned apps. Add some below.")
            font.pixelSize: 13
            color: Theme.on_surface_variant
        }

        Column {
            width: parent.width
            move: Transition { NumberAnimation { properties: "y"; duration: 260; easing.type: Easing.OutCubic } }

            Repeater {
                // ScriptModel: sıralama değişince satırlar yeniden yaratılmaz, kayar.
                model: ScriptModel { values: DockPins.apps }

                Item {
                    id: pin
                    required property var modelData
                    required property int index

                    width: parent?.width ?? 0
                    height: 44

                    AppIcon {
                        id: pinIcon
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        entry: pin.modelData
                    }

                    Text {
                        anchors { left: pinIcon.right; leftMargin: 14; right: actions.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        text: pin.modelData.name
                        font.pixelSize: 14
                        color: Theme.on_surface
                    }

                    Row {
                        id: actions
                        anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                        spacing: 4

                        SmallButton {
                            icon: "arrow_upward"
                            usable: pin.index > 0
                            onClicked: DockPins.move(pin.modelData.id, -1)
                        }
                        SmallButton {
                            icon: "arrow_downward"
                            usable: pin.index < DockPins.apps.length - 1
                            onClicked: DockPins.move(pin.modelData.id, 1)
                        }
                        SmallButton {
                            icon: "close"
                            onClicked: DockPins.remove(pin.modelData.id)
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        width: parent.width
        height: 44
        radius: 22
        color: Theme.surface_container_high
        border.width: search.activeFocus ? 2 : 0
        border.color: Theme.primary

        Text {
            x: 16
            anchors.verticalCenter: parent.verticalCenter
            text: "search"
            font.family: "Material Symbols Rounded"
            font.pixelSize: 20
            color: Theme.primary
        }

        TextInput {
            id: search
            anchors { fill: parent; leftMargin: 46; rightMargin: 16 }
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            font.pixelSize: 14
            color: Theme.on_surface
        }

        Text {
            anchors { left: search.left; verticalCenter: parent.verticalCenter }
            visible: search.text === ""
            text: I18n.t("Eklenecek uygulamayı ara", "Search for an app to add")
            font.pixelSize: 14
            color: Theme.on_surface_variant
        }
    }

    Grid {
        id: grid
        columns: 2
        spacing: 8

        Repeater {
            model: page.others

            Rectangle {
                id: choice
                required property var modelData

                width: (page.width - grid.spacing) / 2
                height: 48
                radius: area.containsMouse && !page.full ? 16 : 24
                color: area.containsMouse && !page.full ? Theme.surface_container_high : Theme.surface_container
                opacity: page.full ? 0.5 : 1
                Behavior on radius { NumberAnimation { duration: 200; easing.type: Easing.OutBack } }

                AppIcon {
                    id: choiceIcon
                    x: 14
                    anchors.verticalCenter: parent.verticalCenter
                    entry: choice.modelData
                }

                Text {
                    anchors { left: choiceIcon.right; leftMargin: 12; right: plus.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    text: choice.modelData.name
                    font.pixelSize: 13
                    color: Theme.on_surface
                }

                Text {
                    id: plus
                    anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                    text: "add"
                    font.family: "Material Symbols Rounded"
                    font.pixelSize: 22
                    color: Theme.primary
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: page.full ? Qt.ArrowCursor : Qt.PointingHandCursor
                    onClicked: DockPins.add(choice.modelData.id)
                }
            }
        }
    }
}
