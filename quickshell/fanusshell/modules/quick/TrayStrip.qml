// Arka planda çalışan uygulamalar: tepsi simgeleri ve panelin içinde açılan menüleri.
// Menü ayrı pencere değil: açılır pencerede imleç panelden çıkmış sayılıyor.
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs.theme
import qs.services

Column {
    id: strip

    property var items: SystemTray.items.values
    property var menuItem: null    // menüsü açık uygulama
    property var trail: []         // girilen alt menüler
    readonly property bool menuOpen: menuItem !== null
    readonly property var entries: (trail.length > 0 ? sub.children?.values : top.children?.values) ?? []

    signal activated               // bir şey açıldı: panel kapansın

    function reset(): void {
        trail = [];
        menuItem = null;
    }

    function toggleMenu(item): void {
        if (!item.hasMenu)
            return;
        const next = menuItem === item ? null : item;
        reset();
        menuItem = next;
    }

    function primary(item): void {
        // Bazı uygulamalar yalnızca menü sunar; tıklayınca açacak pencereleri yoktur.
        if (item.onlyMenu) {
            toggleMenu(item);
            return;
        }
        item.activate();
        reset();
        activated();
    }

    function choose(entry): void {
        if (!entry.enabled)
            return;
        if (entry.hasChildren) {
            trail = trail.concat([entry]);
            return;
        }
        entry.triggered();
        reset();
        activated();
    }

    function back(): void {
        trail = trail.slice(0, -1);
    }

    onItemsChanged: if (menuItem && !items.includes(menuItem)) reset()

    visible: items.length > 0
    spacing: 6

    // Alt menü açıkken de kök tutulur; bırakılırsa girdileri yok oluyor.
    QsMenuOpener {
        id: top
        menu: strip.menuItem?.menu ?? null
    }
    QsMenuOpener {
        id: sub
        menu: strip.trail.length > 0 ? strip.trail[strip.trail.length - 1] : null
    }

    Text {
        x: 4
        text: I18n.t("Arka planda", "Running in background")
        font.pixelSize: 12
        color: Theme.on_surface_variant
    }

    Flow {
        width: parent.width
        spacing: 6

        Repeater {
            model: ScriptModel { values: strip.items }

            Rectangle {
                id: app
                required property var modelData
                readonly property bool selected: strip.menuItem === modelData
                width: 44
                height: 44
                z: area.containsMouse ? 1 : 0
                radius: selected ? 15 : 22
                color: selected ? Theme.secondary_container : Theme.glassHigh
                scale: area.pressed ? 0.88 : 1
                Behavior on radius { SpringAnimation { spring: 4; damping: 0.35; epsilon: 0.1 } }
                Behavior on color { ColorAnimation { duration: 150 } }
                Behavior on scale { SpringAnimation { spring: 5; damping: 0.4; epsilon: 0.001 } }

                IconImage {
                    anchors.centerIn: parent
                    implicitSize: 26
                    source: app.modelData?.icon ?? ""
                }

                // İmlecin üstündeki uygulamanın adı.
                Rectangle {
                    // Kenardaki simgede de kartın dışına taşmasın.
                    x: Math.max(-app.x, Math.min((app.width - width) / 2, strip.width - app.x - width))
                    y: -24
                    width: Math.min(name.implicitWidth + 18, strip.width)
                    height: 22
                    radius: 11
                    color: Theme.surface_container_highest
                    scale: area.containsMouse ? 1 : 0
                    visible: scale > 0.01
                    Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack } }

                    Text {
                        id: name
                        anchors.centerIn: parent
                        width: Math.min(implicitWidth, parent.width - 18)
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        text: app.modelData?.title || app.modelData?.tooltipTitle || app.modelData?.id || ""
                        font.pixelSize: 12
                        color: Theme.on_surface
                    }
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: mouse => {
                        if (mouse.button === Qt.RightButton)
                            strip.toggleMenu(app.modelData);
                        else
                            strip.primary(app.modelData);
                    }
                }
            }
        }
    }

    Rectangle {
        visible: strip.menuOpen
        width: parent.width
        height: list.height + 12
        radius: 22
        color: Theme.glassHigh

        ListView {
            id: list
            x: 6
            y: 6
            width: parent.width - 12
            height: Math.min(contentHeight, 220)
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: ScriptModel { values: strip.entries }

            header: MenuRow {
                width: list.width
                visible: strip.trail.length > 0
                height: visible ? 30 : 0
                symbol: "chevron_left"
                label: I18n.t("Geri", "Back")
                onClicked: strip.back()
            }

            delegate: Item {
                id: row
                required property var modelData
                width: list.width
                height: modelData.isSeparator ? 9 : 30

                Rectangle {
                    visible: row.modelData.isSeparator
                    anchors { left: parent.left; right: parent.right; margins: 10; verticalCenter: parent.verticalCenter }
                    height: 1
                    color: Theme.glassEdge
                }

                MenuRow {
                    anchors.fill: parent
                    visible: !row.modelData.isSeparator
                    enabled: row.modelData.enabled ?? false
                    label: row.modelData.text ?? ""
                    symbol: row.modelData.buttonType === QsMenuButtonType.None ? ""
                        : row.modelData.checkState === Qt.Checked ? "check" : " "
                    arrow: row.modelData.hasChildren ?? false
                    onClicked: strip.choose(row.modelData)
                }
            }
        }
    }

    component MenuRow: Rectangle {
        id: menuRow

        property string label
        property string symbol
        property bool arrow: false

        signal clicked

        radius: 15
        color: hover.containsMouse ? Theme.surface_container_highest : "transparent"
        opacity: enabled ? 1 : 0.45

        Text {
            id: mark
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            width: menuRow.symbol !== "" ? 18 : 0
            text: menuRow.symbol
            font.family: "Material Symbols Rounded"
            font.pixelSize: 17
            color: Theme.on_surface
        }

        Text {
            anchors { left: mark.right; leftMargin: menuRow.symbol !== "" ? 6 : 0; right: parent.right; rightMargin: 28; verticalCenter: parent.verticalCenter }
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: menuRow.label
            font.pixelSize: 13
            color: Theme.on_surface
        }

        Text {
            visible: menuRow.arrow
            anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
            text: "chevron_right"
            font.family: "Material Symbols Rounded"
            font.pixelSize: 17
            color: Theme.on_surface_variant
        }

        MouseArea {
            id: hover
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: menuRow.clicked()
        }
    }
}
