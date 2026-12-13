// Kilidin durumu ve PAM doğrulaması (hyprlock ile aynı PAM ayarı).
import QtQuick
import Quickshell
import Quickshell.Services.Pam
import qs.services

Scope {
    id: auth

    property bool preview: false // pencere önizlemesi: hiçbir şey kilitli değil
    property bool busy: false
    property bool failed: false
    property bool unlocking: false
    property string pending: ""
    property int failures: 0

    signal wrong
    signal unlocked // çıkış animasyonu bitince

    function submit(password) {
        if (busy || unlocking || password === "")
            return;
        pending = password;
        busy = true;
        failed = false;
        if (!pam.start())
            broken();
    }

    function succeed() {
        unlocking = true;
        finish.start();
    }

    // Kilidi açmadan çık: scripts/lock.sh yerine hyprlock başlatır.
    function fallback() {
        if (preview) {
            console.warn(I18n.t("önizleme: burada hyprlock devralırdı", "preview: hyprlock would take over here"));
            busy = false;
            return;
        }
        Qt.exit(1);
    }

    function broken() {
        console.warn(I18n.t("PAM kullanılamıyor, hyprlock'a geçiliyor", "PAM unavailable, switching to hyprlock"));
        fallback();
    }

    Timer {
        id: finish
        interval: 520 // LockView'daki çıkış animasyonu kadar
        onTriggered: auth.unlocked()
    }

    PamContext {
        id: pam
        config: "hyprlock"
        // Sahte PAM ayarı yalnızca önizlemede kabul edilir (kilit yokken).
        configDirectory: auth.preview && Quickshell.env("FANUSSHELL_PAM_DIR") ? Quickshell.env("FANUSSHELL_PAM_DIR") : "/etc/pam.d"

        onPamMessage: {
            if (responseRequired)
                respond(auth.pending);
        }

        onCompleted: result => {
            auth.pending = "";
            auth.busy = false;
            if (result === PamResult.Success) {
                auth.succeed();
            } else if (result === PamResult.Error) {
                auth.broken();
            } else {
                auth.failed = true;
                auth.wrong();
                // faillock varsayılanı 3 hatada hesabı 10 dk kilitler: ondan önce
                // denenmiş kilide (hyprlock) geç.
                if (++auth.failures >= 2)
                    auth.fallback();
            }
        }

        onError: auth.broken()
    }
}
