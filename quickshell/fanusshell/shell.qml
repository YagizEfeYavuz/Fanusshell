// Fanusshell arayüz katmanının giriş noktası: `qs -c fanusshell`
// Üst bar yok.
import QtQuick
import Quickshell
import qs.modules.clipboard
import qs.modules.desktop
import qs.modules.dock
import qs.modules.launcher
import qs.modules.notifications
import qs.modules.osd
import qs.modules.powermenu
import qs.modules.quick
import qs.modules.settings
import qs.services

ShellRoot {
    // Güncellemede ekranın (videonun) üstüne "yeniden yüklendi" balonu çıkmasın.
    Connections {
        target: Quickshell
        function onReloadCompleted() { Quickshell.inhibitReloadPopup(); }
        function onReloadFailed() { Quickshell.inhibitReloadPopup(); }
    }

    DesktopWidgets {} // masaüstü widget'ları (pencerelerin altında)
    Dock {}       // alt dock
    Launcher {}   // Super+Space
    Clipboard {}  // Super+V
    Osd {}        // ses / parlaklık göstergesi
    QuickPanel {} // sağ alt köşe / Super+A
    Popups {}     // bildirim balonları
    PowerMenu {}  // Ctrl+Alt+Del
    Settings {}   // Super+I
    Overview {}   // Super+Tab
    Cheatsheet {} // Super+F1
    BatteryWatch {} // düşük pil uyarısı
}
