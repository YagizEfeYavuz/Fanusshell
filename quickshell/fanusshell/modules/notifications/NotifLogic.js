// Bildirim kartının saf mantığı (ekransız, test edilebilir).
.pragma library

// Simge yokken gösterilen baş harf; ilk kod noktası alınır (emoji bölünmesin).
function initial(appName) {
    const first = Array.from(appName ?? "")[0];
    return first ? first.toLocaleUpperCase("tr") : "?";
}

// Geçen süre kısa yazı olarak; tr(türkçe, ingilizce) arayüz diline göre seçer.
function ago(elapsedMs, tr) {
    const min = Math.floor(Math.max(0, elapsedMs) / 60000);
    if (min < 1)
        return tr("şimdi", "now");
    if (min < 60)
        return tr(min + " dk", min + " min");
    const hour = Math.floor(min / 60);
    if (hour < 24)
        return tr(hour + " sa", hour + " h");
    const day = Math.floor(hour / 24);
    return tr(day + " g", day + " d");
}

// NotificationUrgency: Low = 0, Normal = 1, Critical = 2.
function kind(urgency) {
    return urgency === 0 ? "low" : urgency === 2 ? "critical" : "normal";
}

// Fanusshell kendi bildirimlerinde simgeyi "glyph:<Material Symbols adı>" ile verir.
function glyphOf(appIcon) {
    return typeof appIcon === "string" && appIcon.startsWith("glyph:") ? appIcon.slice(6) : "";
}

function defaultAction(actions) {
    return Array.from(actions ?? []).find(a => a.identifier === "default") ?? null;
}

// Düğme olarak gösterilecekler: varsayılan eylem karta tıklanınca çalışır, metni boş olan gizlenir.
function visibleActions(actions) {
    return Array.from(actions ?? []).filter(a => a.identifier !== "default" && a.text !== "");
}
