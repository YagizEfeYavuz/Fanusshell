import QtQuick
import Quickshell
import qs.modules.notifications
import "Check.js" as T

ShellRoot {
    id: test
    property int opened: 0
    property int expired: 0
    property int expiredCritical: 0
    property int expiredHeld: 0
    property int activated: 0

    // Sahte bildirimler: RetainableLock gerçek bir QObject ister.
    component Fake: QtObject {
        property int id: 1
        property string appName: "Firefox"
        property string appIcon: ""
        property string summary: "İndirme tamamlandı"
        property string body: "dosya.iso"
        property string image: ""
        property int urgency: 1
        property int expireTimeout: 0
        property var actions: []
    }

    Fake {
        id: download
        actions: [
            { identifier: "default", text: "Aç", invoke: () => test.opened++ },
            { identifier: "folder", text: "Klasörde göster", invoke: () => {} }
        ]
    }
    Fake { id: battery; appName: "Fanusshell"; appIcon: "glyph:battery_alert"; urgency: 2 }
    Fake { id: quiet; urgency: 0; actions: [{ identifier: "default", text: "", invoke: () => {} }] }
    Fake { id: timed }
    Fake { id: held }
    Fake { id: critTimed; urgency: 2 }

    FloatingWindow {
        implicitWidth: 372
        implicitHeight: 700
        color: "#1a1a1e"

        Column {
            x: 6
            y: 6
            width: 360
            spacing: 6

            NotificationCard { id: cDownload; width: parent.width; notification: download; onActivated: test.activated++ }
            NotificationCard { id: cBattery; width: parent.width; notification: battery }
            NotificationCard { id: cQuiet; width: parent.width; notification: quiet }
            NotificationCard { id: cTimed; width: parent.width; notification: timed; lifetime: 300; onExpired: test.expired++ }
            NotificationCard { id: cHeld; width: parent.width; notification: held; lifetime: 300; hovered: true; onExpired: test.expiredHeld++ }
            NotificationCard { id: cCrit; width: parent.width; notification: critTimed; lifetime: 300; onExpired: test.expiredCritical++ }
        }
    }

    Timer {
        interval: 200; running: true
        onTriggered: {
            T.check(cDownload.kind === "normal" && !cDownload.critical, "normal bildirim");
            T.check(cDownload.buttons.length === 1 && cDownload.buttons[0].identifier === "folder",
                "yalnızca 'Klasörde göster' düğmesi: " + cDownload.buttons.length);
            T.check(cBattery.kind === "critical" && cBattery.glyph === "battery_alert", "pil: kritik + simge");
            T.check(cQuiet.kind === "low" && cQuiet.buttons.length === 0, "düşük öncelik, yalnızca default: düğme yok");
            cDownload.activate();
            T.check(test.opened === 1, "karta tıklamak varsayılan eylemi çalıştırır: " + test.opened);
            cQuiet.activate(); // varsayılan eylemi boş metinli de olsa çökmemeli
        }
    }

    Timer {
        interval: 900; running: true
        onTriggered: {
            T.check(test.expired === 1, "süre dolunca expired: " + test.expired);
            T.check(test.expiredCritical === 0, "kritik kart kendiliğinden kapanmaz");
            T.check(test.expiredHeld === 0, "fare üstündeyken süre dolmaz");
            cHeld.hovered = false;
            resume.start();
        }
    }

    Timer {
        id: resume; interval: 600
        onTriggered: {
            T.check(test.expiredHeld === 1, "fare ayrılınca süre devam edip dolar: " + test.expiredHeld);
            T.check(test.activated === 1, "tıklanan kart kapanınca activated yayar: " + test.activated);
            console.log("TEST-DONE");
            Qt.quit();
        }
    }
}
