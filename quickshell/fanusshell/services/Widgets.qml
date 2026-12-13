// Masaüstü widget'larının durumu (~/.config/fanusshell/widgets.json) ve ortak verileri.
// Widget'lar yalnızca görünümdür; her ekranda aynı veriyi buradan okurlar.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: store

    readonly property var catalog: [
        { id: "clock", label: "Büyük saat", icon: "schedule", file: "ClockWidget", x: 48, y: 56 },
        { id: "analog", label: "Kurabiye saat", icon: "nest_clock_farsight_analog", file: "AnalogWidget" },
        { id: "date", label: "Tarih", icon: "today", file: "DateWidget" },
        { id: "calendar", label: "Takvim", icon: "calendar_month", file: "CalendarWidget" },
        { id: "weather", label: "Hava durumu", icon: "partly_cloudy_day", file: "WeatherWidget" },
        { id: "media", label: "Müzik çalar", icon: "music_note", file: "MediaWidget" },
        { id: "battery", label: "Pil", icon: "battery_full", file: "BatteryWidget" },
        { id: "system", label: "Sistem", icon: "memory", file: "SystemWidget" },
        { id: "progress", label: "Zaman çizgisi", icon: "hourglass_top", file: "ProgressWidget" },
        { id: "timer", label: "Zamanlayıcı", icon: "timer", file: "TimerWidget" },
        { id: "note", label: "Not", icon: "sticky_note_2", file: "NoteWidget" },
        { id: "sliders", label: "Ses ve ışık", icon: "tune", file: "SlidersWidget" },
        { id: "toggles", label: "Hızlı anahtarlar", icon: "toggle_on", file: "TogglesWidget" },
        { id: "apps", label: "Uygulamalar", icon: "apps", file: "AppsWidget" },
        { id: "mascot", label: "Fanusshell maskotu", icon: "sound_detection_dog_barking", file: "MascotWidget" }
    ]

    readonly property alias city: saved.city
    readonly property alias note: saved.note
    property int layoutSerial: 0 // "yerleri sıfırla" isteği

    function isOn(id) { return saved.items[id]?.on ?? false; }
    function position(id) {
        const item = saved.items[id];
        return Number.isFinite(item?.x) && Number.isFinite(item?.y) ? { x: item.x, y: item.y } : null;
    }
    function patch(id, values) {
        const items = Object.assign({}, saved.items);
        items[id] = Object.assign({}, items[id], values);
        saved.items = items;
    }
    function setOn(id, on) { patch(id, { on: on }); }
    function toggle(id) { setOn(id, !isOn(id)); }
    function move(id, x, y) { patch(id, { x: Math.round(x), y: Math.round(y) }); }
    function resetLayout() {
        const items = {};
        for (const [id, item] of Object.entries(saved.items))
            items[id] = { on: item.on };
        saved.items = items;
        layoutSerial++;
    }
    function setCity(name) {
        saved.city = name.trim();
        weather = null;
        weatherError = false;
        Qt.callLater(fetchWeather);
    }
    function setNote(text) { saved.note = text; }

    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", Quickshell.env("HOME") + "/.config/fanusshell"])

    FileView {
        path: Quickshell.env("HOME") + "/.config/fanusshell/widgets.json"
        blockLoading: true
        printErrors: false
        // Yazma olay sonuna ertelenir (bkz. DockPins.qml).
        onAdapterUpdated: Qt.callLater(save)
        function save() { writeAdapter(); }

        JsonAdapter {
            id: saved
            property var items: ({ clock: { on: true } })
            property string city: ""
            property string note: ""
        }
    }

    // --- Hava durumu: yalnızca widget açık ve şehir yazılıysa sorulur. ---
    property var weather: null
    property bool weatherError: false
    readonly property bool wantsWeather: isOn("weather") && city !== ""
    onWantsWeatherChanged: if (wantsWeather && weather === null) fetchWeather()

    function fetchWeather() {
        if (!wantsWeather || weatherRequest.running)
            return;
        weatherRequest.command = ["curl", "-sf", "--max-time", "15",
            "https://wttr.in/" + encodeURIComponent(city) + "?format=j1&lang=tr"];
        weatherRequest.running = true;
    }

    Process {
        id: weatherRequest
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const data = JSON.parse(text);
                    const now = data.current_condition[0];
                    const today = data.weather[0];
                    store.weather = {
                        temp: now.temp_C,
                        code: Number(now.weatherCode),
                        text: now.lang_tr?.[0]?.value ?? now.weatherDesc[0].value,
                        max: today.maxtempC,
                        min: today.mintempC
                    };
                    store.weatherError = false;
                } catch (e) {
                    store.weatherError = true;
                }
            }
        }
    }

    Timer {
        interval: 30 * 60 * 1000
        repeat: true
        running: store.wantsWeather
        onTriggered: store.fetchWeather()
    }

    // --- Sistem ölçümleri (0..1) ---
    property real cpu: 0
    property real memory: 0
    property real disk: 0
    property var lastCpu: null

    Process {
        id: stats
        command: ["sh", "-c", "head -n1 /proc/stat; grep -E '^(MemTotal|MemAvailable):' /proc/meminfo; df -P / | tail -n1"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n");
                if (lines.length < 4)
                    return;
                const t = lines[0].split(/\s+/).slice(1, 9).map(Number);
                const total = t.reduce((a, b) => a + b, 0);
                const idle = t[3] + t[4];
                if (store.lastCpu && total > store.lastCpu.total)
                    store.cpu = 1 - (idle - store.lastCpu.idle) / (total - store.lastCpu.total);
                store.lastCpu = { total: total, idle: idle };
                const kb = line => Number(line.split(/\s+/)[1]);
                store.memory = 1 - kb(lines[2]) / kb(lines[1]);
                store.disk = parseInt(lines[3].split(/\s+/)[4]) / 100;
            }
        }
    }

    Timer {
        interval: 2500
        repeat: true
        triggeredOnStart: true
        running: store.isOn("system")
        onTriggered: stats.running = true
    }

    // --- Zamanlayıcı ---
    property int timerTotal: 25 * 60
    property int timerLeft: 25 * 60
    property bool timerRunning: false
    property real timerEnd: 0

    function timerSet(minutes) {
        timerRunning = false;
        timerTotal = minutes * 60;
        timerLeft = timerTotal;
    }
    function timerToggle() {
        if (!timerRunning) {
            if (timerLeft <= 0)
                timerLeft = timerTotal;
            timerEnd = Date.now() + timerLeft * 1000;
        }
        timerRunning = !timerRunning;
    }

    Timer {
        interval: 250
        repeat: true
        running: store.timerRunning
        onTriggered: {
            store.timerLeft = Math.max(0, Math.ceil((store.timerEnd - Date.now()) / 1000));
            if (store.timerLeft === 0) {
                store.timerRunning = false;
                Quickshell.execDetached(["notify-send", "-a", "Fanusshell", "Süre doldu",
                    Math.round(store.timerTotal / 60) + " dakikalık zamanlayıcı bitti."]);
            }
        }
    }
}
