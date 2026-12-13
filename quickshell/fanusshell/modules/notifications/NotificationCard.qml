// Tek bildirim; balonda ve hızlı ayarlar listesinde aynı kart kullanılır.
import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.theme

Item {
    id: card

    required property var notification

    signal activated

    property real offset: 0 // yana kayma
    property real squash: 1 // kaybolurken yükseklik
    property bool leaving: false

    function leave(delay, direction) {
        if (leaving)
            return;
        leaving = true;
        wait.duration = delay ?? 0;
        slide.to = (direction ?? 1) * (width + 40);
        out.start();
    }

    height: face.height * squash

    // Kapatılan bildirim, kart kayıp gidene kadar silinmesin; yoksa yazılar boşalıyor.
    RetainableLock {
        object: card.notification
        locked: true
    }

    SequentialAnimation {
        id: out
        PauseAnimation { id: wait }
        NumberAnimation { id: slide; target: card; property: "offset"; duration: 240; easing.type: Easing.InCubic }
        NumberAnimation { target: card; property: "squash"; to: 0; duration: 180; easing.type: Easing.OutCubic }
        ScriptAction { script: card.activated() }
    }

    NumberAnimation {
        id: back
        target: card; property: "offset"; to: 0
        duration: 320; easing.type: Easing.OutBack
    }

    Rectangle {
        id: face
        x: card.offset
        width: card.width
        height: column.height + 24
        radius: 22
        color: Theme.glassHigh
        border.width: 1
        border.color: Theme.glassEdge
        opacity: 1 - Math.min(1, Math.abs(card.offset) / card.width)

    MouseArea {
        property real start: 0
        property bool swiped: false

        anchors.fill: parent
        onPressed: mouse => {
            back.stop();
            start = mapToItem(null, mouse.x, 0).x;
            swiped = false;
        }
        onPositionChanged: mouse => {
            const dx = mapToItem(null, mouse.x, 0).x - start;
            if (Math.abs(dx) > 8)
                swiped = true;
            if (swiped && !card.leaving)
                card.offset = dx;
        }
        onCanceled: back.start()
        onReleased: {
            if (!swiped)
                card.leave(0);
            else if (Math.abs(card.offset) > card.width * 0.3)
                card.leave(0, Math.sign(card.offset));
            else
                back.start();
        }
    }

    Column {
        id: column
        x: 14
        y: 12
        width: parent.width - 28
        spacing: 3

        Text {
            width: parent.width
            elide: Text.ElideRight
            text: card.notification?.appName ?? ""
            textFormat: Text.PlainText
            font.pixelSize: 11
            color: Theme.primary
        }

        Text {
            width: parent.width
            elide: Text.ElideRight
            text: card.notification?.summary ?? ""
            textFormat: Text.PlainText
            font.pixelSize: 13
            font.weight: Font.Medium
            color: Theme.on_surface
        }

        Text {
            width: parent.width
            visible: text !== ""
            wrapMode: Text.Wrap
            maximumLineCount: 4
            elide: Text.ElideRight
            text: card.notification?.body ?? ""
            textFormat: Text.PlainText
            font.pixelSize: 12
            color: Theme.on_surface_variant
        }

        // Ekran görüntüsü önizlemesi. Başka uygulamaların resmi çoğunlukla avatar
        // olduğu için yalnızca Fanusshell'in kendi bildirimlerinde büyük gösterilir.
        ClippingRectangle {
            visible: card.notification?.appName === "Fanusshell" && card.notification?.image !== ""
            width: parent.width
            height: 120
            radius: 14
            color: "transparent"

            Image {
                anchors.fill: parent
                source: parent.visible ? card.notification.image : ""
                fillMode: Image.PreserveAspectFit
                sourceSize.width: 640
                asynchronous: true
            }
        }

        Row {
            spacing: 6
            topPadding: 4
            visible: (card.notification?.actions.length ?? 0) > 0

            Repeater {
                model: card.notification?.actions ?? []

                Rectangle {
                    id: button
                    required property var modelData
                    visible: modelData.text !== ""
                    width: caption.width + 24
                    height: 28
                    radius: 14
                    color: Theme.secondary_container

                    Text {
                        id: caption
                        anchors.centerIn: parent
                        text: button.modelData.text
                        font.pixelSize: 12
                        color: Theme.on_secondary_container
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: button.modelData.invoke()
                    }
                }
            }
        }
    }
    }
}
