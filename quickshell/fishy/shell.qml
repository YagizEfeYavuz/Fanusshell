// Fishy arayüz katmanının giriş noktası: `qs -c fishy`
// Bilerek bar / panel yok; yalnızca istek gelince görünen katmanlar var.
import Quickshell
import qs.modules.corner
import qs.modules.powermenu
import qs.modules.settings

ShellRoot {
    PowerMenu {}
    CornerMenu {} // sağ alt köşe
    Settings {}   // ayarlar penceresi (Super+I)
}
