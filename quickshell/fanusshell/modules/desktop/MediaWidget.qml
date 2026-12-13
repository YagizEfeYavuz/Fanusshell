// Android 13 tarzı müzik kartı: çalarken dalgalanan ilerleme çizgisi.
import QtQuick
import Quickshell.Services.Mpris
import Quickshell.Widgets
import qs.theme
import qs.services

Item {
    id: media

    readonly property var player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null
    readonly property bool playing: player?.isPlaying ?? false
    readonly property real progress: player && player.length > 0 ? Math.min(1, player.position / player.length) : 0
    readonly property color tone: Theme.secondary_container

    implicitWidth: 320
    implicitHeight: 148

    // position kendiliğinden bildirilmez; dalga da bu vuruşla ilerler.
    Timer {
        interval: 50
        repeat: true
        running: media.playing
        onTriggered: {
            media.player.positionChanged();
            wave.phase += 0.22;
            wave.requestPaint();
        }
    }

    ClippingRectangle {
        id: art
        x: 16
        y: 16
        width: 64
        height: 64
        radius: media.playing ? 20 : 32
        color: Theme.glassHigh
        Behavior on radius { NumberAnimation { duration: 320; easing.type: Easing.OutBack } }

        Glyph {
            anchors.centerIn: parent
            text: "music_note"
            size: 30
        }

        Image {
            anchors.fill: parent
            source: media.player?.trackArtUrl ?? ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            sourceSize.width: 128
        }
    }

    Column {
        anchors { left: art.right; leftMargin: 14; right: parent.right; rightMargin: 16; verticalCenter: art.verticalCenter }

        Text {
            width: parent.width
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: media.player?.trackTitle || I18n.t("Çalan bir şey yok", "Nothing playing")
            font.pixelSize: 15
            font.weight: Font.Medium
            color: Theme.on_secondary_container
        }

        Text {
            width: parent.width
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: media.player?.trackArtist || I18n.t("Bir şarkı açınca burada görünür", "Play a song to see it here")
            font.pixelSize: 12
            color: Theme.on_surface_variant
        }
    }

    Canvas {
        id: wave
        property real phase: 0
        property real amplitude: media.playing ? 4 : 0
        Behavior on amplitude { NumberAnimation { duration: 300 } }
        onAmplitudeChanged: requestPaint()

        x: 16
        y: 88
        width: parent.width - 32
        height: 14

        Connections {
            target: media
            function onProgressChanged() { wave.requestPaint(); }
        }

        onPaint: {
            const c = getContext("2d");
            c.reset();
            const mid = height / 2, end = Math.max(4, width * media.progress);
            c.lineWidth = 4;
            c.lineCap = "round";
            c.strokeStyle = Theme.primary;
            c.beginPath();
            for (let x = 2; x <= end; x += 2) {
                const y = mid + amplitude * Math.sin(x / 7 - phase);
                x === 2 ? c.moveTo(x, y) : c.lineTo(x, y);
            }
            c.stroke();
            if (end + 8 < width) {
                c.strokeStyle = Theme.glassHigh;
                c.beginPath();
                c.moveTo(end + 8, mid);
                c.lineTo(width - 2, mid);
                c.stroke();
            }
        }
    }

    Row {
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 8 }
        spacing: 10

        RoundButton { size: 36; icon: "skip_previous"; onClicked: media.player?.previous() }
        RoundButton {
            size: 36
            icon: media.playing ? "pause" : "play_arrow"
            active: media.playing
            onClicked: media.player?.togglePlaying()
        }
        RoundButton { size: 36; icon: "skip_next"; onClicked: media.player?.next() }
    }
}
