import QtQuick
import Quickshell
import qs.modules.quick
import "Check.js" as T

ShellRoot {
    id: test
    property int step: 0
    property int closes: 0

    FloatingWindow {
        implicitWidth: 372
        implicitHeight: 360
        color: "#1a1a1e"

        TrayStrip {
            id: strip
            x: 12
            y: 12
            width: 348
            onActivated: test.closes++
        }
    }

    function labels() {
        return strip.entries.filter(e => !e.isSeparator).map(e => e.text).join(",");
    }
    function entry(text) {
        return strip.entries.find(e => e.text === text);
    }

    Timer {
        interval: 700; repeat: true; running: true
        onTriggered: {
            const item = strip.items[0];
            switch (test.step++) {
            case 0: break; // uygulamanın kaydolmasını bekle
            case 1:
                T.check(strip.items.length === 1 && strip.visible, "tepsi öğesi görünüyor");
                strip.primary(item);
                T.check(test.closes === 1 && !strip.menuOpen, "sol tık açar ve paneli kapatır");
                strip.toggleMenu(item);
                break;
            case 2:
                T.check(test.labels() === "Göster,Durum,Çıkış", "menü girdileri: " + test.labels());
                strip.toggleMenu(item);
                T.check(!strip.menuOpen, "ikinci sağ tık menüyü kapatır");
                strip.toggleMenu(item);
                break;
            case 3:
                strip.choose(test.entry("Durum"));
                break;
            case 4:
                T.check(test.labels() === "Meşgul", "alt menü: " + test.labels());
                strip.back();
                T.check(test.labels() === "Göster,Durum,Çıkış", "geri dönüş: " + test.labels());
                strip.choose(test.entry("Durum"));
                break;
            case 5:
                strip.choose(test.entry("Meşgul"));
                T.check(test.closes === 2 && !strip.menuOpen, "seçince menü ve panel kapanır");
                strip.toggleMenu(item);
                break;
            case 6:
                strip.reset();
                T.check(!strip.menuOpen && strip.trail.length === 0, "panel kapanınca menü sıfırlanır");
                strip.primary({ onlyMenu: true, hasMenu: true, menu: null });
                T.check(strip.menuOpen && test.closes === 2, "yalnız menülü öğede sol tık menüyü açar");
                strip.reset();
                strip.toggleMenu(item);
                break;
            case 7:
                strip.choose(test.entry("Çıkış")); // sahte uygulama kapanır
                strip.toggleMenu(item);
                break;
            case 8: break;
            default:
                T.check(strip.items.length === 0 && !strip.menuOpen && !strip.visible, "uygulama kapanınca bölüm ve menü gider");
                console.log("TEST-DONE");
                Qt.quit();
            }
        }
    }
}
