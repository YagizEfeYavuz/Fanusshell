// Pano geçmişinin verisi (cliphist) ve görsel önizleme kopyaları.
// Önizlemeler yalnızca RAM'deki klasörde durur; kayıt silinince ya da pencere
// kapanınca onlar da silinir.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var entries: [] // { line, id, text, image }
    readonly property string thumbDir: Quickshell.env("XDG_RUNTIME_DIR") + "/fanusshell-clip"

    function thumbPath(id) { return thumbDir + "/" + id; }
    function clearThumbs() { Quickshell.execDetached(["rm", "-rf", "--", thumbDir]); }

    function refresh() { list.running = true; }

    function close() {
        entries = [];
        clearThumbs();
    }

    function copy(entry) {
        Quickshell.execDetached(["sh", "-c", 'printf "%s" "$1" | cliphist decode | wl-copy', "sh", entry.line]);
    }

    function remove(entry) {
        entries = entries.filter(e => e !== entry);
        Quickshell.execDetached(["sh", "-c", 'printf "%s" "$1" | cliphist delete; rm -f -- "$2"', "sh", entry.line, thumbPath(entry.id)]);
    }

    function wipe() {
        entries = [];
        Quickshell.execDetached(["cliphist", "wipe"]);
        clearThumbs();
    }

    Process {
        id: list
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: root.entries = text.split("\n").filter(l => l !== "").slice(0, 200).map(line => {
                const tab = line.indexOf("\t");
                const body = line.slice(tab + 1);
                const image = body.startsWith("[[ binary data") && /(png|jpg|jpeg|bmp|webp|gif)/.test(body);
                return { line: line, id: line.slice(0, tab), text: body, image: image };
            })
        }
    }
}
