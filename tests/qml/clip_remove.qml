import QtQuick
import Quickshell
import qs.services

ShellRoot {
    Component.onCompleted: ClipHistory.remove({ line: "1\tfoto", id: "1" });
    Timer {
        interval: 800; running: true
        onTriggered: { console.log("TEST-DONE"); Qt.quit(); }
    }
}
