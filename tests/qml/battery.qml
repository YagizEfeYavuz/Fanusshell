import QtQuick
import Quickshell
import qs.services

ShellRoot {
    BatteryWatch { id: watch; present: true; onBattery: false; level: 0.15 }
    Timer {
        interval: 300; running: true
        onTriggered: {
            watch.onBattery = true;  // %15 pilde: ilk uyarı
            watch.level = 0.14;      // tekrar etmez
            watch.level = 0.09;      // acil uyarı
            watch.level = 0.05;      // tekrar etmez
            watch.onBattery = false; // prize takıldı: sıfırlanır
            watch.level = 0.80;
            watch.onBattery = true;  // dolu: uyarı yok
            watch.level = 0.19;      // yeni boşalmada yeniden
            done.start();
        }
    }
    Timer { id: done; interval: 500; onTriggered: { console.log("TEST-DONE"); Qt.quit(); } }
}
