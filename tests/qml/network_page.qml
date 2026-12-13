import QtQuick
import Quickshell
import Quickshell.Networking
import qs.modules.settings
import "Check.js" as T

ShellRoot {
    NetworkPage { id: page; width: 600 }

    function net(name, known, security) {
        return {
            name: name, known: known, security: security, connected: false, calls: [],
            connect() { this.calls.push("connect"); },
            disconnect() { this.calls.push("disconnect"); },
            forget() { this.calls.push("forget"); }
        };
    }

    Timer {
        interval: 200; running: true
        onTriggered: {
            const saved = net("ev", true, WifiSecurityType.Wpa2Psk);
            page.pick(saved);
            T.check(saved.calls.join() === "connect" && page.asking === "", "kayıtlı ağ doğrudan bağlanır");
            page.failed(saved);
            T.check(page.asking === "ev", "bağlanamayınca yeni parola sorulur");
            T.check(page.error !== "", "hata yazılır");

            page.forget(saved);
            T.check(saved.calls.join() === "connect,forget" && page.asking === "" && page.error === "", "ağ unutulur");

            const open = net("kafe", false, WifiSecurityType.Open);
            page.failed(open);
            T.check(page.asking === "", "açık ağda parola sorulmaz");
            console.log("TEST-DONE");
            Qt.quit();
        }
    }
}
