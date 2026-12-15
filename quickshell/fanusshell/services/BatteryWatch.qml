// Düşük pil uyarısı: pildeyken %20'de bir kez, %10'da acil olarak bir kez daha.
// Prize takılınca sıfırlanır.
import QtQuick
import Quickshell
import Quickshell.Services.UPower
import qs.services

Scope {
    id: watch

    property bool present: UPower.displayDevice?.isLaptopBattery ?? false
    property real level: UPower.displayDevice?.percentage ?? 0 // 0..1
    property bool onBattery: UPower.onBattery
    property int warned: 0 // 0: yok, 1: %20 söylendi, 2: %10 söylendi

    onPresentChanged: check()
    onLevelChanged: check()
    onOnBatteryChanged: check()
    Component.onCompleted: check()

    function check() {
        if (!onBattery) {
            warned = 0;
            return;
        }
        // UPower değerleri gelmeden seviye 0 görünür.
        if (!present || level <= 0)
            return;
        const step = level <= 0.10 ? 2 : level <= 0.20 ? 1 : 0;
        if (step <= warned)
            return;
        warned = step;
        Quickshell.execDetached(["notify-send", "-a", "Fanusshell", "-i", "glyph:battery_alert", "-u", step === 2 ? "critical" : "normal",
            step === 2 ? I18n.t("Pil bitmek üzere", "Battery almost empty") : I18n.t("Pil azaldı", "Battery low"),
            I18n.percent(Math.round(level * 100)) + I18n.t(" kaldı. Şarja tak.", " left. Plug in the charger.")]);
    }
}
