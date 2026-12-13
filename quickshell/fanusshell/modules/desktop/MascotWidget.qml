// Güç menüsündeki maskot; tıklayınca zıplar.
import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: mascot

    readonly property bool bare: true
    readonly property string own: Quickshell.env("HOME") + "/.config/fanusshell/power."

    implicitWidth: 166
    implicitHeight: 146

    property string picture: ""

    // Güç menüsüyle aynı sıra: kendi resmin varsa o, yoksa Fanusshell maskotu.
    Process {
        command: ["sh", "-c", 'for f in "$1webp" "$1gif" "$2"; do [ -f "$f" ] && { printf %s "$f"; break; }; done',
            "sh", mascot.own, Quickshell.shellDir + "/assets/mascot.webp"]
        running: true
        stdout: StdioCollector { onStreamFinished: mascot.picture = text }
    }

    AnimatedImage {
        id: image
        width: parent.width
        height: parent.height
        fillMode: Image.PreserveAspectFit
        source: mascot.picture === "" ? "" : "file://" + mascot.picture
        speed: hop.running ? 2 : 1
    }

    SequentialAnimation {
        id: hop
        NumberAnimation { target: image; property: "y"; to: -28; duration: 220; easing.type: Easing.OutQuad }
        NumberAnimation { target: image; property: "y"; to: 0; duration: 420; easing.type: Easing.OutBounce }
    }

    // Sürükleme alttaki alanda kalsın diye yalnızca dokunuşu dinler.
    TapHandler {
        onTapped: hop.restart()
    }
}
