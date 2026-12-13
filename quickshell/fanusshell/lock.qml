// Kilit ekranı ayrı bir Quickshell süreci olarak çalışır (scripts/lock.sh):
// ana kabuk çökse ya da yeniden yüklense de kilit etkilenmez.
// FANUSSHELL_LOCK_MODE: "" gerçek kilit, "test" 30 sn sonra kendiliğinden açılır,
// "preview" kilitlemeden pencerede gösterir.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.modules.lock
import qs.services

ShellRoot {
    id: root

    readonly property string mode: Quickshell.env("FANUSSHELL_LOCK_MODE") ?? ""
    readonly property bool preview: mode === "preview"

    LockAuth {
        id: lockAuth
        preview: root.preview
        onUnlocked: {
            sessionLock.locked = false;
            quit.start();
        }
    }

    // Kilit isteği compositor'a ulaşmadan süreç kapanmasın.
    Timer {
        id: quit
        interval: 200
        onTriggered: Qt.quit()
    }

    WlSessionLock {
        id: sessionLock
        locked: !root.preview
        onLockedChanged: if (!locked && !root.preview && !lockAuth.unlocking) lockAuth.fallback()

        WlSessionLockSurface {
            color: "black"

            LockView {
                anchors.fill: parent
                auth: lockAuth
            }
        }
    }

    // Birkaç saniyede ekran gerçekten kilitlenemediyse hyprlock devralsın.
    Timer {
        interval: 4000
        running: !root.preview
        onTriggered: if (sessionLock.locked && !sessionLock.secure) lockAuth.fallback()
    }

    Timer {
        interval: 30000
        running: root.mode === "test"
        onTriggered: lockAuth.succeed()
    }

    LazyLoader {
        active: root.preview

        FloatingWindow {
            title: I18n.t("Fanusshell Kilit Önizleme", "Fanusshell Lock Preview")
            implicitWidth: 1366
            implicitHeight: 768
            color: "black"
            onClosed: Qt.quit()

            LockView {
                anchors.fill: parent
                auth: lockAuth
            }
        }
    }
}
