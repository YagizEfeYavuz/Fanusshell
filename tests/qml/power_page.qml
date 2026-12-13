import QtQuick
import Quickshell
import qs.modules.settings
import qs.services
import "Check.js" as T

ShellRoot {
    PowerPage { id: page; width: 600 }
    Timer {
        interval: 200; running: true
        onTriggered: {
            I18n.choice = "en";
            T.check(page.batteryText(0.5, true) === "50% · on battery", "en: " + page.batteryText(0.5, true));
            T.check(page.batteryText(1, false) === "100% · plugged in", "en prizde: " + page.batteryText(1, false));
            I18n.choice = "tr";
            T.check(page.batteryText(0.5, true) === "%50 · pilde", "tr: " + page.batteryText(0.5, true));
            console.log("TEST-DONE");
            Qt.quit();
        }
    }
}
