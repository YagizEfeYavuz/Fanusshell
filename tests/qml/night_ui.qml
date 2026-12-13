import QtQuick
import Quickshell
import qs.services
import "Check.js" as T

ShellRoot {
    property int step: 0
    Component.onCompleted: NightLight.refresh()
    Timer {
        interval: 700; repeat: true; running: true
        onTriggered: {
            if (step === 0) {
                T.check(NightLight.available && !NightLight.on, "başta kapalı ve kullanılabilir");
                NightLight.toggle();
            } else if (step === 1) {
                T.check(NightLight.on && NightLight.temperature === 4000, "açıldı");
                NightLight.setTemperature(3000);
            } else {
                T.check(NightLight.temperature === 3000, "sıcaklık değişti");
                console.log("TEST-DONE");
                Qt.quit();
            }
            step++;
        }
    }
}
