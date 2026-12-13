// Shell genelinde paylaşılan durum (köşe menüsü ve ayarlar aynı değeri görür).
pragma Singleton

import QtQuick
import Quickshell

Singleton {
    property alias keepAwake: saved.keepAwake // kilit ve uyku durdurulsun mu
    property bool settingsOpen: false
    property string settingsPage: "appearance"

    // QML yeniden yüklense de korunur; oturum kapanınca sıfırlanır.
    PersistentProperties {
        id: saved
        reloadableId: "prefs"
        property bool keepAwake: false
    }
}
