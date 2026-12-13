// Shell genelinde paylaşılan durum (köşe menüsü ve ayarlar aynı değeri görür).
pragma Singleton

import QtQuick
import Quickshell

Singleton {
    property alias keepAwake: saved.keepAwake // kilit ve uyku durdurulsun mu
    property bool settingsOpen: false
    property bool launcherOpen: false
    property bool clipboardOpen: false
    property bool panelVisible: false // hızlı ayarlar ekranda mı
    property bool panelPinned: false // hızlı ayarlar tuşla sabitlendi mi
    property string settingsPage: "appearance"

    // QML yeniden yüklense de korunur; oturum kapanınca sıfırlanır.
    PersistentProperties {
        id: saved
        reloadableId: "prefs"
        property bool keepAwake: false
    }
}
