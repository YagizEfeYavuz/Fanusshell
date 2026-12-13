// Yapışkan not; yazdıkça kaydedilir.
import QtQuick
import qs.theme
import qs.services

Item {
    readonly property real radius: 28
    readonly property color tone: Theme.primary_container

    implicitWidth: 240
    implicitHeight: 180

    Flickable {
        id: scroll
        anchors { fill: parent; margins: 18 }
        contentHeight: editor.implicitHeight
        clip: true
        interactive: contentHeight > height

        TextEdit {
            id: editor
            width: scroll.width
            height: Math.max(scroll.height, implicitHeight)
            wrapMode: TextEdit.Wrap
            textFormat: TextEdit.PlainText
            selectByMouse: true
            font.pixelSize: 15
            color: Theme.on_primary_container
            selectionColor: Theme.primary
            selectedTextColor: Theme.on_primary
            Component.onCompleted: text = Widgets.note

            // Dosya, widget oluştuktan sonra okunabilir: kayıtlı not gelince göster.
            Connections {
                target: Widgets
                function onNoteChanged() {
                    if (!editor.activeFocus && editor.text !== Widgets.note)
                        editor.text = Widgets.note;
                }
            }
            onTextChanged: if (activeFocus) save.restart()
            Keys.onEscapePressed: focus = false
        }
    }

    Text {
        anchors { fill: scroll }
        visible: editor.text === "" && !editor.activeFocus
        wrapMode: Text.WordWrap
        text: I18n.t("Not yazmak için tıkla", "Click to write a note")
        font.pixelSize: 15
        color: Theme.on_primary_container
        opacity: 0.7
    }

    Timer {
        id: save
        interval: 600
        onTriggered: Widgets.setNote(editor.text)
    }
}
