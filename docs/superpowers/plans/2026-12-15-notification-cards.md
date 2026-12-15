# Bildirim kartları Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Bildirim kartına simge, zaman, kalan-süre çubuğu, aciliyet görünümü ve "karta tıkla = varsayılan eylem" davranışı eklemek.

**Architecture:** Saf mantık (baş harf, "2 dk" biçimi, aciliyet türü, eylem süzme) `NotifLogic.js` içinde, QML testiyle sınanır. `NotificationCard.qml` yerinde yeniden düzenlenir ve geri sayımı kendisi yürütür (`lifetime`, `expired`, fareyle duraklama). Balon ve hızlı ayarlar listesi aynı kartı kullanmaya devam eder.

**Tech Stack:** Quickshell (QML), Qt Quick, bash test çerçevesi (`tests/lib.sh` `run_qml`).

**Spec:** `docs/superpowers/specs/2026-12-15-notification-cards-design.md`

## Global Constraints

- Renkler yalnızca `qs.theme` içindeki `Theme` singleton'ından; yeni bağımlılık yok.
- Metinler `I18n.t("Türkçe", "English")` ile iki dilli.
- Kaydırarak kapatma, giriş/çıkış animasyonları, buzlu cam zemin, DND, en çok 4 balon değişmez.
- `Popups.qml` ve `QuickPanel.qml` (satır ~474) aynı `NotificationCard`'ı kullanır; listede süre çubuğu görünmez (`lifetime` 0).
- Simge yazı tipi: `"Material Symbols Rounded"` (bkz. `modules/desktop/Glyph.qml`); uygulama simgesi `Quickshell.iconPath(name, true)`.
- Kritik bildirim (`NotificationUrgency.Critical`) süre dolunca kapanmaz.
- Testler `tests/run.sh` ile çalışır; shellcheck `-S error` temiz olmalı.

## Review Focus

- Boş `appName`: simge yerine `?` baş harfi, çökme yok. (Task 1)
- İlk karakter Türkçe/emoji/birleşik: `Array.from` ile ilk kod noktası alınır, `İ`/`ı` doğru büyütülür. (Task 1)
- Saat geri alınırsa negatif süre: "şimdi" yazar, "-3 dk" yazmaz. (Task 1)
- Yalnızca `default` eylemi olan bildirim: hiç chip çıkmaz, boş satır kalmaz. (Task 1, 2)
- Metni boş eylem ve tek karakterlik gövde: chip gizlenir, gövde boşsa satır yok. (Task 1, 2)
- Kapatılırken kart: `RetainableLock` yüzünden yazılar boşalmaz (mevcut davranış korunur). (Task 2)
- Kritik kartta `lifetime` verilse bile `expired` hiç gelmez. (Task 3)
- Fare üstündeyken süre dolmaz, ayrılınca kalan süreden devam eder. (Task 3)

---

### Task 1: Saf mantık yardımcıları

**Files:**
- Create: `quickshell/fanusshell/modules/notifications/NotifLogic.js`
- Create: `tests/qml/notif_logic.qml`
- Create: `tests/test_notif_logic.sh`

**Interfaces:**
- Produces (`.pragma library` JS, `import "NotifLogic.js" as L`):
  - `initial(appName: string): string` — ilk kod noktası büyük harf (`"tr"` locale); boşsa `"?"`.
  - `ago(elapsedMs: number, tr: (t: string, e: string) => string): string` — `<60 sn` "şimdi"/"now"; dakika "N dk"/"N min"; saat "N sa"/"N h"; gün "N g"/"N d"; negatif → şimdi.
  - `kind(urgency: number): "low"|"normal"|"critical"` — 0 low, 2 critical, diğer normal.
  - `glyphOf(appIcon: string): string` — `"glyph:battery_alert"` → `"battery_alert"`, aksi halde `""`.
  - `visibleActions(actions: array): array` — `identifier === "default"` ve boş `text` olanları çıkarır.
  - `defaultAction(actions: array): object|null`.

- [ ] **Step 1: Write the failing test** — `tests/qml/notif_logic.qml` (örnek: `tests/qml/quick.qml` gibi `ShellRoot` + `Timer`, `Check.js` kullanır). Doğrulamalar:
  `initial("firefox")==="F"`, `initial("")==="?"`, `initial("ışık")==="I"`, `initial("😀 x")==="😀"`;
  `ago(0,tr)==="şimdi"`, `ago(59999,tr)==="şimdi"`, `ago(120000,tr)==="2 dk"`, `ago(3*3600e3,tr)==="3 sa"`, `ago(2*86400e3,tr)==="2 g"`, `ago(-5000,tr)==="şimdi"` (`tr = (t,e)=>t`), ve `tr = (t,e)=>e` ile `"2 min"`;
  `kind(0)==="low"`, `kind(1)==="normal"`, `kind(2)==="critical"`;
  `glyphOf("glyph:battery_alert")==="battery_alert"`, `glyphOf("firefox")===""`, `glyphOf("")===""`;
  `visibleActions([{identifier:"default",text:"Aç"},{identifier:"a",text:""},{identifier:"b",text:"Klasörde göster"}])` yalnızca `b`'yi döndürür; `defaultAction` aynı listede ilk öğeyi, `default` yoksa `null` döndürür.
  Çalıştırıcı: `tests/test_notif_logic.sh` → `. "$(dirname -- "$0")/lib.sh"; run_qml notif_logic; finish`.
- [ ] **Step 2: Run to verify it fails** — `tests/run.sh notif_logic` → KALDI (dosya yok; quickshell yoksa "atlandı" çıkar: CI'daki gibi quickshell'li ortamda çalıştır).
- [ ] **Step 3: Implement** `NotifLogic.js` (`.pragma library`) yukarıdaki imzalarla. Not: test dosyası `import "../modules/notifications/NotifLogic.js"` yerine `run_qml` shell'i kopyaladığı için `import "modules/notifications/NotifLogic.js" as L` kullanır.
- [ ] **Step 4: Run to verify it passes** — `tests/run.sh notif_logic` → geçti; `shellcheck -s bash -S error tests/test_notif_logic.sh`.
- [ ] **Step 5: Commit** — `git add` üç dosya; `git commit -m "notifications: pure helpers for card (initial, ago, kind, actions)"`.

### Task 2: Kart düzeni, simge, zaman, ✕, aciliyet ve varsayılan eylem

**Files:**
- Modify: `quickshell/fanusshell/services/Notifs.qml`
- Modify: `quickshell/fanusshell/modules/notifications/NotificationCard.qml`
- Create: `tests/qml/notif_card.qml`, `tests/test_notif_card.sh`

**Interfaces:**
- Consumes: Task 1 işlevleri.
- Produces:
  - `Notifs.sentAt(n): real` — `n.id` ile `onNotification` anında kaydedilen `Date.now()`; kayıt yoksa `Date.now()`.
  - `NotificationCard`: `property bool timed` yerine yok; yeni salt-okunur `readonly property string kind`, `readonly property string glyph`, `property real now` (30 sn'de bir Timer ile güncellenir), mevcut `signal activated` korunur.

- [ ] **Step 1: Write the failing test** — `tests/qml/notif_card.qml`: `NotificationCard`'a sahte bir bildirim ver (`{appName:"Firefox", appIcon:"", summary:"İndirme tamamlandı", body:"dosya.iso", urgency:1, image:"", expireTimeout:0, id:1, actions:[{identifier:"default",text:"Aç",invoke(){invoked++}},{identifier:"x",text:"Klasörde göster",invoke(){}}]}`). Doğrula: `card.kind==="normal"`; başlık satırı metni "Firefox"; yalnızca bir chip ("Klasörde göster") görünür; karta `mouseClick` simülasyonu `default` eylemini bir kez çağırır; `urgency:2` için `card.kind==="critical"`; `appIcon:"glyph:battery_alert"` için `card.glyph==="battery_alert"`. Sahte nesne `RetainableLock`'u bozarsa: kilidi `Loader { active: notification instanceof QtObject ... }` ile koşullu yap ve bunu plana not olarak commit mesajına yaz.
- [ ] **Step 2: Run to verify it fails** — `tests/run.sh notif_card` → KALDI.
- [ ] **Step 3: Implement** (a) `Notifs.qml`: `property var stamps: ({})`, `onNotification` içinde `stamps[n.id] = Date.now()`; `function sentAt(n)`. (b) `NotificationCard.qml`: sol 40 px yuvarlak simge (`glyph` doluysa `Material Symbols Rounded`, yoksa `Quickshell.iconPath(appIcon, true)` resmi, o da boşsa `L.initial(appName)`); başlık satırı `appName · L.ago(now - Notifs.sentAt(n), I18n.t)`; sağda ✕ (opaklık 0.55, kart üstünde 1; tıklama `card.leave(0)`); `kind` kritikse `Theme.error_container` zemin ve `Theme.on_error_container` simge, düşükse `opacity 0.72` ve başlık `Font.Normal`; chip'ler `L.visibleActions(...)`; kart `MouseArea` `onReleased` (kaydırma yoksa): `L.defaultAction(actions)?.invoke()` varsa çağır, sonra `leave(0)`. Fanusshell ekran görüntüsü önizlemesi korunur.
- [ ] **Step 4: Run to verify it passes** — `tests/run.sh notif_card`, `tests/run.sh notif_logic`.
- [ ] **Step 5: Commit** — `git commit -m "notifications: icon, age, urgency styling and click-to-default-action"`.

### Task 3: Kalan-süre çubuğu ve fareyle duraklatma

**Files:**
- Modify: `quickshell/fanusshell/modules/notifications/NotificationCard.qml`
- Modify: `quickshell/fanusshell/modules/notifications/Popups.qml`
- Modify: `tests/qml/notif_card.qml`

**Interfaces:**
- Consumes: Task 2 kartı.
- Produces: `NotificationCard.property int lifetime` (ms, 0 = süre yok, çubuk gizli), `property bool hovered` (HoverHandler), `signal expired`. Geri sayım `NumberAnimation` ile `remaining` 1→0; `hovered` iken `paused`; `kind==="critical"` iken hiç başlamaz.

- [ ] **Step 1: Write the failing test** — `notif_card.qml`'e ekle: `lifetime: 300` olan normal kart ~450 ms içinde `expired` yayar (sayaç 1); `lifetime: 300` kritik kart 600 ms içinde yaymaz; `lifetime: 300` normal kartta `hovered = true` iken 600 ms yaymaz, sonra `hovered = false` olunca yayar (`hovered` test için yazılabilir olmalı: `property bool hovered: hover.hovered` yerine `hoverOverride` kullanma — `HoverHandler.enabled`'ı kapatıp `card.hovered`'ı doğrudan ata; plan: `hovered` düz `property bool`, `HoverHandler { onHoveredChanged: card.hovered = hovered }`).
- [ ] **Step 2: Run to verify it fails** — `tests/run.sh notif_card` → `expired` yok / `lifetime` bilinmiyor.
- [ ] **Step 3: Implement** kartın altında 3 px'lik `Theme.primary` çubuğu (sol/sağ 14 px iç boşluk, yalnızca `lifetime > 0 && kind !== "critical"`); `Popups.qml`'de `Timer` kaldırılır, `lifetime: toast.modelData.appName === "Fanusshell" && toast.modelData.expireTimeout > 0 ? toast.modelData.expireTimeout : 6000` verilir ve `onExpired: Notifs.hidePopup(modelData)` bağlanır (kritik için kart kendisi saymaz). `QuickPanel.qml` değişmez (`lifetime` varsayılan 0).
- [ ] **Step 4: Run to verify it passes** — `tests/run.sh notif_card`; tüm paket: `tests/run.sh`.
- [ ] **Step 5: Commit** — `git commit -m "notifications: countdown bar that pauses on hover"`.

### Task 4: Pil simgesi, README ve son kontrol

**Files:**
- Modify: `quickshell/fanusshell/services/BatteryWatch.qml` (satır ~33)
- Modify: `README.md`, `README.tr.md` (bildirim/kabuk bölümüne 2-3 satır)
- Modify: `tests/test_battery.sh` / `tests/qml/battery.qml` (mevcut test hangi çağrıyı denetliyorsa)

**Interfaces:** Consumes: `glyph:` appIcon kuralı (Task 1 `glyphOf`).

- [ ] **Step 1: Write the failing test** — mevcut pil testine, `notify-send` çağrısının `-i glyph:battery_alert` içerdiğini denetleyen bir satır ekle (`logged 'notify-send.*-i glyph:battery_alert'`; test `qml/battery.qml` üzerinden çalışıyorsa `execDetached` argüman dizisini aynı şekilde denetle).
- [ ] **Step 2: Run to verify it fails** — `tests/run.sh battery`.
- [ ] **Step 3: Implement** `BatteryWatch.qml`'de `notify-send` argümanlarına `"-i", "glyph:battery_alert"` ekle; README'ye (iki dilde) kartın simge/zaman/süre çubuğu davranışını, karta tıklamanın varsayılan eylemi çalıştırdığını ve Fanusshell betiklerinin `-i glyph:<simge>` kuralını yaz.
- [ ] **Step 4: Run to verify it passes** — `tests/run.sh` (hepsi geçmeli), `shellcheck -s bash -S error scripts/*.sh scripts/fanusshell tests/*.sh`.
- [ ] **Step 5: Commit** — `git commit -m "notifications: battery glyph, docs"`. Elle kontrol (Hyprland'de): `notify-send -a Firefox "İndirme tamamlandı" "dosya.iso"`, `notify-send -u critical -a Fanusshell -i glyph:battery_alert "Pil bitmek üzere" "%5"`, `notify-send -u low "Şarkı değişti"`; fareyle üstüne gel, ✕ ve karta tıkla.
