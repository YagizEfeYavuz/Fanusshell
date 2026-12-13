import QtQuick
import Quickshell
import qs.services
import "Check.js" as T

ShellRoot {
    property int step: 0
    Component.onCompleted: Recorder.refresh()
    Timer {
        interval: 3500; repeat: true; running: true
        onTriggered: {
            if (step === 0) {
                T.check(!Recorder.active, "başta kayıt yok");
                Recorder.toggle();
            } else if (step === 1) {
                T.check(Recorder.active, "kayıt sürüyor");
                Recorder.toggle();
            } else {
                T.check(!Recorder.active, "kayıt durdu");
                console.log("TEST-DONE");
                Qt.quit();
            }
            step++;
        }
    }
}
