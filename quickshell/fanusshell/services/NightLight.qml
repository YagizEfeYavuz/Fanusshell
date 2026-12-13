// Gece ışığının durumu; işi scripts/night.sh yapar. Hızlı ayarlar ve Ayarlar paylaşır.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool on: false
    property int temperature: 4000
    property bool available: false // hyprsunset kurulu mu

    function refresh() { run([]); }
    function toggle() { run(["toggle"]); }
    function setTemperature(kelvin) { run(["temp", String(kelvin)]); }

    // Varsa komutu çalıştır, ardından güncel durumu oku.
    function run(args) {
        if (process.running)
            return;
        process.command = ["sh", "-c",
            'cli="$HOME/.local/bin/fanusshell"; [ "$#" -eq 0 ] || "$cli" night "$@" >/dev/null; "$cli" night status',
            "sh"].concat(args);
        process.running = true;
    }

    Component.onCompleted: refresh()

    Process {
        id: process
        stdout: StdioCollector {
            onStreamFinished: {
                const [state, kelvin, installed] = text.trim().split(" ");
                if (installed === undefined)
                    return;
                root.on = state === "on";
                root.temperature = Number(kelvin);
                root.available = installed === "1";
            }
        }
    }
}
