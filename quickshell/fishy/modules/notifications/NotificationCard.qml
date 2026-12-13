// Tek bildirim; balonda ve hızlı ayarlar listesinde aynı kart kullanılır.
import QtQuick
import qs.theme

Rectangle {
    id: card

    required property var notification

    signal activated

    height: column.height + 24
    radius: 22
    color: Theme.glassHigh
    border.width: 1
    border.color: Theme.glassEdge

    MouseArea {
        anchors.fill: parent
        onClicked: card.activated()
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
