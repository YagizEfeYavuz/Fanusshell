// Material You kapatma menüsü.
//   qs ipc -c fishy call powermenu toggle | open | close
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.theme

Scope {
    id: root

    property bool shown: false
    property int selected: 0
    property string armed: "" // ikinci basışı bekleyen eylemin kimliği

    // confirm: true olanlar iki kez basılmak ister (yanlışlıkla kapatmaya karşı).
    readonly property var actions: [
        { id: "shutdown", label: "Kapat", icon: "power_settings_new", key: Qt.Key_K, confirm: true,
          command: ["systemctl", "poweroff"] },
        { id: "reboot", label: "Yeniden Başlat", icon: "restart_alt", key: Qt.Key_Y, confirm: true,
          command: ["systemctl", "reboot"] },
        // hypridle yoksa uyumadan önce kilidi biz açarız.
        { id: "suspend", label: "Uyku", icon: "bedtime", key: Qt.Key_U, confirm: false,
          command: ["sh", "-c", "pidof hypridle >/dev/null || { pidof hyprlock || hyprlock & sleep 1; }; systemctl suspend"] },
        { id: "logout", label: "Oturumu Kapat", icon: "logout", key: Qt.Key_O, confirm: true,
          command: ["sh", "-c", "hyprctl dispatch 'hl.dsp.exit()' || loginctl terminate-session \"$XDG_SESSION_ID\""] },
        { id: "lock", label: "Kilitle", icon: "lock", key: Qt.Key_L, confirm: false,
          command: ["sh", "-c", "pidof hypridle >/dev/null && loginctl lock-session || pidof hyprlock || hyprlock"] }
    ]

    function show(): void {
        // Menü odaklanmış ekranda açılsın.
        const name = Hyprland.focusedMonitor?.name;
        window.screen = Quickshell.screens.find(s => s.name === name) ?? Quickshell.screens[0];
        armed = "";
        selected = actions.length - 1; // varsayılan seçim en zararsızı: Kilitle
        shown = true;
        keys.forceActiveFocus();
    }

    function hide(): void {
        shown = false;
        armed = "";
    }

    function select(index: int): void {
        selected = (index + actions.length) % actions.length;
        if (armed !== actions[selected].id)
            armed = "";
    }

    function activate(index: int): void {
        const action = actions[index];
        select(index);
        if (action.confirm && armed !== action.id) {
            armed = action.id;
            return;
        }
        hide();
        Quickshell.execDetached(action.command);
    }

    // Menüdeki maskot (assets/mascot.py ile üretilen özgün çizim).
    // Kendi resmin için: ~/.config/fishy/power.webp ya da power.gif
    property string mascot: ""

    Process {
        running: true
        command: ["sh", "-c", 'for f in "$HOME/.config/fishy/power.webp" "$HOME/.config/fishy/power.gif" "$1"; do [ -f "$f" ] && { printf %s "$f"; break; }; done', "sh", Quickshell.shellDir + "/assets/mascot.webp"]
        stdout: StdioCollector { onStreamFinished: root.mascot = text }
    }

    IpcHandler {
        target: "powermenu"

        function toggle(): void { root.shown ? root.hide() : root.show(); }
        function open(): void { root.show(); }
        function close(): void { root.hide(); }
        function isOpen(): bool { return root.shown; }
    }

    // Adı PanelWindow olsa da bu bir bar değil: dört kenara tutturulmuş,
    // kapalıyken hiç var olmayan tam ekran bir layer-shell katmanı.
    PanelWindow {
        id: window

        // 0 = kapalı, 1 = açık; tüm giriş/çıkış animasyonu buna bağlı.
        property real progress: root.shown ? 1 : 0
        Behavior on progress {
            NumberAnimation {
                duration: 260
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.05, 0.7, 0.1, 1.0, 1, 1]
            }
        }

        visible: root.shown || progress > 0.001
        color: "transparent"
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "fishy:powermenu"
        WlrLayershell.keyboardFocus: root.shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        Rectangle {
            anchors.fill: parent
            color: Theme.scrim
            opacity: 0.45 * window.progress
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.hide()
        }

        Item {
            id: keys
            anchors.fill: parent
            focus: true

            Keys.onPressed: event => {
                event.accepted = true;
                if (event.key === Qt.Key_Escape) {
                    root.hide();
                } else if (event.key === Qt.Key_Left || event.key === Qt.Key_Backtab) {
                    root.select(root.selected - 1);
                } else if (event.key === Qt.Key_Right || event.key === Qt.Key_Tab) {
                    root.select(root.selected + 1);
                } else if (event.isAutoRepeat) {
                    // Basılı tutmak onayı atlamasın.
                } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                    root.activate(root.selected);
                } else {
                    const i = root.actions.findIndex(a => a.key === event.key);
                    if (i >= 0)
                        root.activate(i);
                    else
                        event.accepted = false;
                }
            }

            Rectangle {
                id: card
                anchors.centerIn: parent
                width: content.implicitWidth + 48
                height: content.implicitHeight + 48
                radius: 36
                color: Theme.glass
                border.width: 1
                border.color: Theme.outline_variant
                opacity: window.progress
                scale: 0.92 + 0.08 * window.progress

                // Karta tıklamak arkadaki "kapat" alanına düşmesin.
                MouseArea { anchors.fill: parent }

                Column {
                    id: content
                    anchors.centerIn: parent
                    spacing: 18

                    AnimatedImage {
                        anchors.horizontalCenter: parent.horizontalCenter
                        visible: root.mascot !== ""
                        source: root.mascot === "" ? "" : "file://" + root.mascot
                        width: 166
                        height: 146
                        fillMode: Image.PreserveAspectFit
                        playing: window.visible
                        // Onay beklerken hızlanır.
                        speed: root.armed ? 1.8 : 1.0
                        // Menüyle birlikte zıplayarak gelir.
                        scale: 0.4 + 0.6 * window.progress
                        rotation: (1 - window.progress) * -25
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.armed ? "Onaylamak için tekrar bas" : "Ne yapmak istersin?"
                        font.pixelSize: 18
                        color: Theme.on_surface
                    }

                    Row {
                        spacing: 12

                        Repeater {
                            model: root.actions

                            PowerButton {
                                required property var modelData
                                required property int index

                                // Düğmeler soldan sağa sırayla yükselir.
                                readonly property real rise: Math.max(0, Math.min(1, window.progress * 2 - index * 0.2))
                                opacity: rise
                                transform: Translate { y: (1 - rise) * 26 }

                                icon: modelData.icon
                                label: modelData.label
                                selected: root.selected === index
                                armed: root.armed === modelData.id
                                onHovered: root.select(index)
                                onClicked: root.activate(index)
                            }
                        }
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "← →  seç  ·  Enter  uygula  ·  Esc  kapat"
                        font.pixelSize: 12
                        color: Theme.on_surface_variant
                    }
                }
            }
        }
    }
}
