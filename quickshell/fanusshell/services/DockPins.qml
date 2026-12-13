// Dock'a sabitlenen uygulamalar (~/.config/fanusshell/dock.json). Dock ve ayarlar paylaşır.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: store

    readonly property int limit: 14 // daha fazlası küçük ekrana sığmaz

    // Kurulu sabit uygulamalar (DesktopEntry), dock sırasıyla.
    readonly property var apps: {
        DesktopEntries.applications.values; // liste dolunca yeniden hesapla
        return resolve(saved.pinned);
    }

    function resolve(names) {
        const found = [];
        for (const name of names) {
            const entry = DesktopEntries.byId(name) ?? DesktopEntries.heuristicLookup(name);
            if (entry && !found.some(e => e.id === entry.id))
                found.push(entry);
        }
        return found;
    }

    function has(id) { return ids().includes(id); }
    // Değişiklikler önbellekteki "apps" yerine kayıttan hesaplanır: art arda
    // çağrılarda önbellek henüz yenilenmemiş olabiliyor.
    function ids() { return resolve(saved.pinned).map(e => e.id); }
    function add(id) {
        const list = ids();
        if (!list.includes(id) && list.length < limit)
            saved.pinned = list.concat([id]);
    }
    function remove(id) { saved.pinned = ids().filter(other => other !== id); }
    // step: -1 sola, 1 sağa
    function move(id, step) {
        const list = ids();
        const from = list.indexOf(id), to = from + step;
        if (from < 0 || to < 0 || to >= list.length)
            return;
        [list[from], list[to]] = [list[to], list[from]];
        saved.pinned = list;
    }

    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", Quickshell.env("HOME") + "/.config/fanusshell"])

    FileView {
        path: Quickshell.env("HOME") + "/.config/fanusshell/dock.json"
        blockLoading: true
        printErrors: false
        // Yazma olay sonuna ertelenir: aynı anda birkaç değişiklik olunca hemen
        // yazmak kaydı eski haline döndürebiliyor.
        onAdapterUpdated: Qt.callLater(save)
        function save() { writeAdapter(); }

        JsonAdapter {
            id: saved
            property var pinned: ["zen", "kitty", "org.gnome.Nautilus", "code", "discord", "spotify", "steam"]
        }
    }
}
