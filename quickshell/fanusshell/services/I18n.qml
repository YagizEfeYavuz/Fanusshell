// Arayüz dili: ~/.config/fanusshell/lang içinde "tr", "en" ya da "auto".
// Auto (ya da dosya yoksa) sistem diline bakar: tr_* Türkçe, gerisi İngilizce.
//   fanusshell lang tr|en|auto
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string choice: "auto"
    readonly property string system: (Quickshell.env("LC_ALL") || Quickshell.env("LC_MESSAGES")
        || Quickshell.env("LANG") || "").startsWith("tr") ? "tr" : "en"
    readonly property string code: choice === "tr" || choice === "en" ? choice : system
    readonly property bool english: code === "en"

    readonly property var locale: Qt.locale(english ? "en_US" : "tr_TR")
    readonly property string dayFormat: english ? "dddd, MMMM d" : "d MMMM dddd"

    // Yazının iki hali yan yana durur; dil değişince bağlamalar kendiliğinden yenilenir.
    function t(tr, en) {
        return english ? en : tr;
    }

    function percent(value) {
        return english ? value + "%" : "%" + value;
    }

    FileView {
        path: Quickshell.env("HOME") + "/.config/fanusshell/lang"
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.choice = text().trim()
        onLoadFailed: root.choice = "auto"
    }
}
