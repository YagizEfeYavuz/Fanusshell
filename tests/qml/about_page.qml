import QtQuick
import Quickshell
import qs.modules.settings
import qs.services
import "Check.js" as T

ShellRoot {
    AboutPage { id: page; width: 600 }

    Timer {
        interval: 400; running: true
        onTriggered: {
            T.check(page.version === "1.5" && page.phase === "idle", "açılışta sürüm: " + page.version + " / " + page.phase);
            T.check(page.info.model === "ASUS ROG" && page.info.host === "zephyrus" && page.info.cores === 16,
                "cihaz bilgisi: " + JSON.stringify(page.info));
            page.update(); // denetlenmeden güncellenmez
            T.check(page.phase === "idle", "denetim olmadan güncelleme başlamaz");
            page.check();
            T.check(page.phase === "checking", "denetim sürerken: " + page.phase);
            second.start();
        }
    }
    Timer {
        id: second; interval: 600
        onTriggered: {
            T.check(page.phase === "available" && page.latest === "1.6", "yeni sürüm: " + page.phase + " " + page.latest);
            page.update();
            third.start();
        }
    }
    Timer {
        id: third; interval: 600
        onTriggered: {
            T.check(page.phase === "done", "güncelleme bitti: " + page.phase);
            console.log("TEST-DONE");
            Qt.quit();
        }
    }
}
