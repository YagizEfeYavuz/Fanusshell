// Tek bildirim; balonda ve hızlı ayarlar listesinde aynı kart kullanılır.
// Karta tıklamak uygulamanın "default" eylemini çalıştırır (yoksa kartı kapatır).
import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.theme
import qs.services
import "NotifLogic.js" as L

Item {
    id: card

    required property var notification

    signal activated
    signal expired // süre doldu (yalnızca lifetime > 0 ve kritik değilse)

    property real offset: 0 // yana kayma
    property real squash: 1 // kaybolurken yükseklik
    property bool leaving: false
    property int lifetime: 0 // ms; 0 = süresiz (hızlı ayarlar listesi), çubuk görünmez
    property real remaining: 1 // 1 → 0
    property bool hovered: false // fare üstündeyken süre durur
    property real now: Date.now() // "2 dk" yazısı için; yarım dakikada bir yenilenir

    readonly property string kind: L.kind(notification?.urgency ?? 1)
    readonly property bool critical: kind === "critical"
    readonly property string glyph: L.glyphOf(notification?.appIcon ?? "")
    readonly property var buttons: L.visibleActions(notification?.actions)
    readonly property string iconSource: {
        const name = notification?.appIcon ?? "";
        if (glyph !== "" || name === "")
            return "";
        return name.startsWith("/") ? "file://" + name : Quickshell.iconPath(name, true);
    }

    // Kritik bildirim kendiliğinden kapanmaz.
    readonly property bool counting: lifetime > 0 && !critical && !leaving

    function leave(delay, direction) {
        if (leaving)
            return;
        leaving = true;
        wait.duration = delay ?? 0;
        slide.to = (direction ?? 1) * (width + 40);
        out.start();
    }

    // Karta tıklama: varsayılan eylem varsa çalıştır, sonra kapat.
    function activate() {
        L.defaultAction(notification?.actions)?.invoke();
        leave(0);
    }

    height: face.height * squash

    // Kapatılan bildirim, kart kayıp gidene kadar silinmesin; yoksa yazılar boşalıyor.
    RetainableLock {
        object: card.notification
        locked: true
    }

    Timer {
        interval: 30000
        running: true
        repeat: true
        onTriggered: card.now = Date.now()
    }

    NumberAnimation {
        id: countdown
        target: card; property: "remaining"
        from: 1; to: 0
        duration: card.lifetime
        running: card.counting
        paused: card.hovered
        onFinished: card.expired()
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
        height: Math.max(column.height, 40) + 26
        radius: 22
        color: card.critical ? Qt.alpha(Theme.error_container, 0.85) : Theme.glassHigh
        border.width: 1
        border.color: card.critical ? Qt.alpha(Theme.error, 0.35) : Theme.glassEdge
        opacity: (card.kind === "low" ? 0.72 : 1) * (1 - Math.min(1, Math.abs(card.offset) / card.width))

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
                    card.activate();
                else if (Math.abs(card.offset) > card.width * 0.3)
                    card.leave(0, Math.sign(card.offset));
                else
                    back.start();
            }
        }

        // Uygulama simgesi: Material Symbols, tema simgesi ya da baş harf.
        Rectangle {
            id: badge
            x: 14
            y: 13
            width: 40
            height: 40
            radius: 20
            color: card.critical ? Qt.alpha(Theme.on_error_container, 0.18) : Theme.primary_container

            Text {
                anchors.centerIn: parent
                visible: card.glyph !== ""
                text: card.glyph
                font.family: "Material Symbols Rounded"
                font.pixelSize: 22
                color: card.critical ? Theme.on_error_container : Theme.on_primary_container
            }

            Image {
                id: icon
                anchors.centerIn: parent
                visible: card.glyph === "" && status === Image.Ready
                width: 26
                height: 26
                source: card.iconSource
                sourceSize.width: 52
                sourceSize.height: 52
                asynchronous: true
            }

            Text {
                anchors.centerIn: parent
                visible: card.glyph === "" && (card.iconSource === "" || icon.status !== Image.Ready)
                text: L.initial(card.notification?.appName)
                font.pixelSize: 16
                font.weight: Font.Medium
                color: card.critical ? Theme.on_error_container : Theme.on_primary_container
            }
        }

        Column {
            id: column
            x: 66
            y: 13
            width: parent.width - 66 - 14
            spacing: 3

            Item {
                width: parent.width
                height: 20

                Text {
                    id: appName
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, parent.width - age.implicitWidth - 40)
                    elide: Text.ElideRight
                    text: card.notification?.appName ?? ""
                    textFormat: Text.PlainText
                    font.pixelSize: 11
                    font.weight: Font.Medium
                    color: card.critical ? Theme.error : Theme.primary
                }

                Text {
                    id: age
                    anchors.verticalCenter: parent.verticalCenter
                    x: appName.width + 6
                    text: "· " + L.ago(card.now - Notifs.sentAt(card.notification), I18n.t)
                    font.pixelSize: 11
                    color: card.critical ? Theme.on_error_container : Theme.on_surface_variant
                }

                Rectangle {
                    id: close
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 20
                    height: 20
                    radius: 10
                    color: closeArea.containsMouse ? Qt.alpha(Theme.on_surface, 0.16) : "transparent"
                    opacity: hover.hovered ? 1 : 0.55

                    Text {
                        anchors.centerIn: parent
                        text: "close"
                        font.family: "Material Symbols Rounded"
                        font.pixelSize: 14
                        color: card.critical ? Theme.on_error_container : Theme.on_surface_variant
                    }

                    MouseArea {
                        id: closeArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: card.leave(0)
                    }
                }
            }

            Text {
                width: parent.width
                elide: Text.ElideRight
                text: card.notification?.summary ?? ""
                textFormat: Text.PlainText
                font.pixelSize: 14
                font.weight: card.kind === "low" ? Font.Normal : Font.Medium
                color: card.critical ? Theme.on_error_container : Theme.on_surface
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
                color: card.critical ? Qt.alpha(Theme.on_error_container, 0.85) : Theme.on_surface_variant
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
                visible: card.buttons.length > 0

                Repeater {
                    model: card.buttons

                    Rectangle {
                        id: button
                        required property var modelData
                        width: caption.width + 24
                        height: 28
                        radius: 14
                        color: card.critical ? Qt.alpha(Theme.on_error_container, 0.18) : Theme.secondary_container

                        Text {
                            id: caption
                            anchors.centerIn: parent
                            text: button.modelData.text
                            font.pixelSize: 12
                            color: card.critical ? Theme.on_error_container : Theme.on_secondary_container
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: button.modelData.invoke()
                        }
                    }
                }
            }
        }

        // Kalan süre çubuğu.
        Rectangle {
            visible: card.counting
            x: 14
            y: face.height - height
            width: (face.width - 28) * card.remaining
            height: 3
            radius: 1.5
            color: Theme.primary
        }

        HoverHandler {
            id: hover
            onHoveredChanged: card.hovered = hovered
        }
    }
}
