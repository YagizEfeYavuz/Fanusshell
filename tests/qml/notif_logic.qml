import QtQuick
import Quickshell
import "modules/notifications/NotifLogic.js" as L
import "Check.js" as T

ShellRoot {
    Timer {
        interval: 100; running: true
        onTriggered: {
            const tr = (t, e) => t;
            const en = (t, e) => e;
            T.check(L.initial("firefox") === "F", "baş harf");
            T.check(L.initial("") === "?" && L.initial(undefined) === "?", "boş ad: ?");
            T.check(L.initial("ışık") === "I", "Türkçe ı büyür: " + L.initial("ışık"));
            T.check(L.initial("😀 x") === "😀", "emoji bölünmez");

            T.check(L.ago(0, tr) === "şimdi" && L.ago(59999, tr) === "şimdi", "bir dakikadan az: şimdi");
            T.check(L.ago(120000, tr) === "2 dk", "dakika");
            T.check(L.ago(3 * 3600e3, tr) === "3 sa", "saat");
            T.check(L.ago(2 * 86400e3, tr) === "2 g", "gün");
            T.check(L.ago(-5000, tr) === "şimdi", "negatif süre: şimdi");
            T.check(L.ago(120000, en) === "2 min" && L.ago(0, en) === "now", "İngilizce");

            T.check(L.kind(0) === "low" && L.kind(1) === "normal" && L.kind(2) === "critical", "aciliyet türü");

            T.check(L.glyphOf("glyph:battery_alert") === "battery_alert", "glyph adı");
            T.check(L.glyphOf("firefox") === "" && L.glyphOf("") === "" && L.glyphOf(undefined) === "", "glyph değil");

            const actions = [
                { identifier: "default", text: "Aç" },
                { identifier: "a", text: "" },
                { identifier: "b", text: "Klasörde göster" }
            ];
            const shown = L.visibleActions(actions);
            T.check(shown.length === 1 && shown[0].identifier === "b", "yalnızca b görünür");
            T.check(L.defaultAction(actions).identifier === "default", "varsayılan eylem bulunur");
            T.check(L.defaultAction([actions[2]]) === null, "varsayılan yoksa null");
            T.check(L.visibleActions([{ identifier: "default", text: "" }]).length === 0, "yalnızca default: düğme yok");
            T.check(L.visibleActions(undefined).length === 0, "eylem listesi yok");
            console.log("TEST-DONE");
            Qt.quit();
        }
    }
}
