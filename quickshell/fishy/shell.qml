// Fishy arayüz katmanının giriş noktası: `qs -c fishy`
// Üst bar yok.
import Quickshell
import qs.modules.desktop
import qs.modules.dock
import qs.modules.launcher
import qs.modules.notifications
import qs.modules.powermenu
import qs.modules.quick
import qs.modules.settings

ShellRoot {
    Clock {}      // masaüstü saati (pencerelerin altında)
    Dock {}       // alt dock
    Launcher {}   // Super+Space
    QuickPanel {} // sağ alt köşe / Super+A
    Popups {}     // bildirim balonları
    PowerMenu {}  // Ctrl+Alt+Del
    Settings {}   // Super+I
}
