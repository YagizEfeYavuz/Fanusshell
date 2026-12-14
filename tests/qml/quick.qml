import QtQuick
import Quickshell
import qs.modules.quick
import "Check.js" as T

ShellRoot {
    id: test
    property var picked: []
    readonly property var speaker: ({ name: "hoparlor", description: "Hoparlör" })
    readonly property var headset: ({ name: "kulaklik", description: "Kulaklık" })

    FloatingWindow {
        implicitWidth: 372
        implicitHeight: 240
        color: "#1a1a1e"

        Column {
            x: 12
            y: 12
            width: 348

            BatteryStatus {
                id: battery
                present: true
                level: 0.5
                onBattery: true
            }
            VolumeControl {
                id: volume
                width: 348
                sinks: [test.speaker, test.headset]
                current: test.speaker
                pick: node => test.picked.push(node.name)
            }
        }
    }

    Timer {
        interval: 500; running: true
        onTriggered: {
            T.check(battery.visible && battery.icon === "battery_android_3", "yarım pil: " + battery.icon);
            T.check(!battery.low, "yarım pil uyarı rengi almaz");
            battery.level = 1;
            T.check(battery.icon === "battery_android_full", "dolu: " + battery.icon);
            battery.level = 0;
            T.check(battery.icon === "battery_android_1" && battery.low, "boşa yakın: " + battery.icon);
            battery.onBattery = false;
            T.check(battery.icon === "battery_android_bolt" && !battery.low, "şarjda: " + battery.icon);
            battery.present = false;
            T.check(!battery.visible, "pil yoksa gizlenir");

            const closed = volume.height;
            T.check(!volume.open, "liste başta kapalı");
            volume.open = true;
            volume.forceLayout();
            T.check(volume.height > closed, "açılınca liste yer kaplar");
            volume.choose(test.headset);
            T.check(test.picked.join() === "kulaklik" && !volume.open, "seçince çıkış değişir, liste kapanır");
            console.log("TEST-DONE");
            Qt.quit();
        }
    }
}
