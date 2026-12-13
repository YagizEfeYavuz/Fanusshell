// Ekran kaydının durumu; işi scripts/capture.sh yapar.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool active: false

    function refresh() { run([]); }
    function toggle() { run(["screen"]); }

    function run(args) {
        if (process.running)
            return;
        process.command = ["sh", "-c",
            'cli="$HOME/.local/bin/fanusshell"; [ "$#" -eq 0 ] || "$cli" record "$@" >/dev/null; "$cli" record status',
            "sh"].concat(args);
        process.running = true;
    }

    Component.onCompleted: refresh()

    Process {
        id: process
        stdout: StdioCollector { onStreamFinished: root.active = text.trim() === "recording" }
    }
}
