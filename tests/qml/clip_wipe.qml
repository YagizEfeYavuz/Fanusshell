import QtQuick
import Quickshell
import qs.services

ShellRoot {
    Component.onCompleted: ClipHistory.wipe();
    Timer {
        interval: 800; running: true
        onTriggered: { console.log("TEST-DONE"); Qt.quit(); }
    }
}
