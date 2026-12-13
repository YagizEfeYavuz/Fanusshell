// Pano geçmişi (cliphist). Super+V ile açılır.
//   qs ipc -c fanusshell call clipboard toggle
// Enter / tık: panoya kopyala · Shift+Delete: seçileni sil
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import qs.theme
import qs.services

Scope {
    id: root

    readonly property var entries: ClipHistory.entries
    property bool confirmWipe: false

    function matches(query) {
        const q = query.trim().toLocaleLowerCase();
        return q === "" ? entries : entries.filter(e => e.text.toLocaleLowerCase().includes(q));
    }

    function copy(entry) {
        if (!entry)
            return;
        Prefs.clipboardOpen = false;
        ClipHistory.copy(entry);
    }

    function remove(entry) {
        if (entry)
            ClipHistory.remove(entry);
    }

    function wipe() {
        if (!confirmWipe) {
            confirmWipe = true;
            return;
        }
        confirmWipe = false;
        ClipHistory.wipe();
    }

    IpcHandler {
        target: "clipboard"
        function toggle(): void {
            Prefs.launcherOpen = false;
            Prefs.clipboardOpen = !Prefs.clipboardOpen;
        }
        function close(): void { Prefs.clipboardOpen = false; }
    }

    PanelWindow {
        id: window

        property real progress: Prefs.clipboardOpen ? 1 : 0
        Behavior on progress {
            NumberAnimation {
                duration: 260
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.05, 0.7, 0.1, 1.0, 1, 1]
            }
        }

        visible: Prefs.clipboardOpen || progress > 0.001
        color: "transparent"
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "fanusshell:clipboard"
        WlrLayershell.keyboardFocus: Prefs.clipboardOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        onVisibleChanged: {
            root.confirmWipe = false;
            if (visible) {
                ClipHistory.refresh();
                field.forceActiveFocus();
            } else {
                field.text = "";
                ClipHistory.close();
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: Prefs.clipboardOpen = false
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: (parent.height - height) / 2 + (1 - window.progress) * 60
            width: 560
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
                    text: "content_paste_search"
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
                    onTextChanged: view.currentIndex = 0
                    onAccepted: root.copy(view.model[view.currentIndex])

                    Keys.onEscapePressed: Prefs.clipboardOpen = false
                    Keys.onUpPressed: view.decrementCurrentIndex()
                    Keys.onDownPressed: view.incrementCurrentIndex()
                    Keys.onPressed: event => {
                        if (event.key === Qt.Key_Delete && (event.modifiers & Qt.ShiftModifier)) {
                            root.remove(view.model[view.currentIndex]);
                            event.accepted = true;
                        }
                    }
                }

                Text {
                    anchors { left: field.left; verticalCenter: parent.verticalCenter }
                    visible: field.text === ""
                    text: I18n.t("Panoda ara", "Search clipboard")
                    font.pixelSize: 16
                    color: Theme.on_surface_variant
                }
            }

            ListView {
                id: view
                anchors { top: searchBar.bottom; topMargin: 12; left: parent.left; right: parent.right; bottom: footer.top; bottomMargin: 8; leftMargin: 20; rightMargin: 20 }
                clip: true
                spacing: 6
                boundsBehavior: Flickable.StopAtBounds
                highlightMoveDuration: 0
                model: root.matches(field.text)

                delegate: Rectangle {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool current: view.currentIndex === index

                    width: view.width
                    height: modelData.image ? 92 : 56
                    radius: current ? 18 : 28
                    color: current ? Theme.secondary_container : Theme.glassHigh

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onPositionChanged: view.currentIndex = row.index
                        onClicked: root.copy(row.modelData)
                    }

                    Text {
                        visible: !row.modelData.image
                        anchors { left: parent.left; right: trash.left; leftMargin: 20; rightMargin: 8; verticalCenter: parent.verticalCenter }
                        maximumLineCount: 2
                        wrapMode: Text.Wrap
                        elide: Text.ElideRight
                        text: row.modelData.text
                        textFormat: Text.PlainText
                        font.pixelSize: 13
                        color: Theme.on_surface
                    }

                    // Resim kayıtları için küçük önizleme (yalnızca RAM'deki geçici klasöre açılır).
                    ClippingRectangle {
                        id: thumb
                        visible: row.modelData.image
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        width: 128
                        height: 72
                        radius: 14
                        color: "transparent"

                        readonly property string path: ClipHistory.thumbPath(row.modelData.id)

                        Image {
                            id: picture
                            anchors.fill: parent
                            fillMode: Image.PreserveAspectCrop
                            sourceSize.width: 256
                            asynchronous: true
                        }

                        Process {
                            running: row.modelData.image
                            command: ["sh", "-c", 'mkdir -p -m 700 "$(dirname "$2")" && printf "%s" "$1" | cliphist decode > "$2"', "sh", row.modelData.line, thumb.path]
                            onExited: picture.source = "file://" + thumb.path
                        }
                    }

                    Text {
                        visible: row.modelData.image
                        anchors { left: thumb.right; leftMargin: 14; verticalCenter: parent.verticalCenter }
                        text: I18n.t("Görsel", "Image")
                        font.pixelSize: 13
                        color: Theme.on_surface
                    }

                    Text {
                        id: trash
                        anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                        width: 26
                        horizontalAlignment: Text.AlignHCenter
                        opacity: row.current ? 1 : 0
                        text: "delete"
                        font.family: "Material Symbols Rounded"
                        font.pixelSize: 22
                        color: Theme.on_surface_variant

                        MouseArea {
                            anchors.fill: parent
                            enabled: row.current
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.remove(row.modelData)
                        }
                    }
                }
            }

            Text {
                anchors.centerIn: view
                visible: view.count === 0
                text: field.text === "" ? I18n.t("Kopyaladıkların burada görünür", "What you copy shows up here") : I18n.t("Eşleşen kayıt yok", "No matches")
                font.pixelSize: 14
                color: Theme.on_surface_variant
            }

            Item {
                id: footer
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 20 }
                height: 32

                Rectangle {
                    anchors.right: parent.right
                    visible: root.entries.length > 0
                    width: wipeText.width + 32
                    height: 32
                    radius: 16
                    color: root.confirmWipe ? Theme.error : Theme.glassHigh

                    Text {
                        id: wipeText
                        anchors.centerIn: parent
                        text: root.confirmWipe ? I18n.t("Hepsi silinsin mi?", "Delete everything?") : I18n.t("Tümünü sil", "Delete all")
                        font.pixelSize: 12
                        color: root.confirmWipe ? Theme.surface : Theme.on_surface
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.wipe()
                    }
                }
            }
        }
    }
}
