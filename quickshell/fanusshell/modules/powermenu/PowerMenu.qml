// Material You kapatma menüsü.
//   qs ipc -c fanusshell call powermenu toggle | open | close
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.theme
import qs.services

Scope {
    id: root

    property bool shown: false
    property int selected: 0
    property string armed: "" // ikinci basışı bekleyen eylemin kimliği

    // confirm: true olanlar iki kez basılmak ister (yanlışlıkla kapatmaya karşı).
    readonly property var actions: [
        { id: "shutdown", label: I18n.t("Kapat", "Shut down"), icon: "power_settings_new", key: Qt.Key_K, confirm: true,
          command: ["systemctl", "poweroff"] },
        { id: "reboot", label: I18n.t("Yeniden Başlat", "Restart"), icon: "restart_alt", key: Qt.Key_Y, confirm: true,
          command: ["systemctl", "reboot"] },
        // hypridle yoksa uyumadan önce kilidi biz açarız.
        { id: "suspend", label: I18n.t("Uyku", "Sleep"), icon: "bedtime", key: Qt.Key_U, confirm: false,
          command: ["sh", "-c", "pidof hypridle >/dev/null || { \"$HOME/.local/bin/fanusshell\" lock & sleep 1; }; systemctl suspend"] },
        { id: "logout", label: I18n.t("Oturumu Kapat", "Log out"), icon: "logout", key: Qt.Key_O, confirm: true,
          command: ["sh", "-c", "hyprctl dispatch 'hl.dsp.exit()' || loginctl terminate-session \"$XDG_SESSION_ID\""] },
        { id: "lock", label: I18n.t("Kilitle", "Lock"), icon: "lock", key: Qt.Key_L, confirm: false,
          command: ["sh", "-c", "exec \"$HOME/.local/bin/fanusshell\" lock"] }
    ]

    // Seçilen düğme parlarken komut kısa süre bekler; Esc bu arada iptal eder.
    property string fired: ""
    property var pending: []
    Timer {
        id: run
        interval: 280
        onTriggered: {
            const command = root.pending;
            root.hide();
            Quickshell.execDetached(command);
        }
    }

    function show(): void {
        // Menü odaklanmış ekranda açılsın.
        const name = Hyprland.focusedMonitor?.name;
        window.screen = Quickshell.screens.find(s => s.name === name) ?? Quickshell.screens[0];
        run.stop();
        fired = "";
        armed = "";
        selected = actions.length - 1; // varsayılan seçim en zararsızı: Kilitle
        shown = true;
        keys.forceActiveFocus();
    }

    function hide(): void {
        run.stop();
        shown = false;
        armed = "";
    }

    function select(index: int): void {
        selected = (index + actions.length) % actions.length;
        if (armed !== actions[selected].id)
            armed = "";
    }

    function activate(index: int): void {
        if (fired !== "")
            return;
        const action = actions[index];
        select(index);
        if (action.confirm && armed !== action.id) {
            armed = action.id;
            return;
        }
        pending = action.command;
        fired = action.id;
        run.restart();
    }

    // Menüdeki maskot (assets/mascot.py ile üretilen özgün çizim).
    // Kendi resmin için: ~/.config/fanusshell/power.webp ya da power.gif
    property string mascot: ""

    Process {
        running: true
        command: ["sh", "-c", 'for f in "$HOME/.config/fanusshell/power.webp" "$HOME/.config/fanusshell/power.gif" "$1"; do [ -f "$f" ] && { printf %s "$f"; break; }; done', "sh", Quickshell.shellDir + "/assets/mascot.webp"]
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
        // Giriş yaylanarak, çıkış hızlanarak: tek eğri kapanışı bir anda olmuş gösteriyor.
        property real progress: 0
        readonly property bool wanted: root.shown
        onWantedChanged: {
            if (wanted) {
                leaving.stop();
                entering.restart();
            } else {
                entering.stop();
                leaving.restart();
            }
        }

        NumberAnimation {
            id: entering
            target: window; property: "progress"; to: 1
            duration: 360; easing.type: Easing.OutBack; easing.overshoot: 0.8
        }
        SequentialAnimation {
            id: leaving
            PauseAnimation { duration: 110 }
            NumberAnimation { target: window; property: "progress"; to: 0; duration: 260; easing.type: Easing.InCubic }
        }

        visible: root.shown || progress > 0.001
        color: "transparent"
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "fanusshell:powermenu"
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
                        text: root.armed ? I18n.t("Onaylamak için tekrar bas", "Press again to confirm") : I18n.t("Ne yapmak istersin?", "What would you like to do?")
                        font.pixelSize: 18
                        color: Theme.on_surface
                    }

                    Row {
                        spacing: 12

                        Repeater {
                            model: root.actions

                            PowerButton {
                                id: power
                                required property var modelData
                                required property int index

                                // Açılışta soldan sağa sıçrayarak gelir, kapanışta sağdan sola düşer.
                                property real pop: 0
                                property real dim: root.fired !== "" && root.fired !== modelData.id ? 0.2 : 1
                                Behavior on dim { NumberAnimation { duration: 180 } }
                                opacity: pop * dim
                                transform: [
                                    Translate { y: (1 - power.pop) * 44 },
                                    Scale { origin.x: power.width / 2; origin.y: power.height / 2
                                        xScale: 0.4 + 0.6 * power.pop; yScale: xScale },
                                    Rotation { origin.x: power.width / 2; origin.y: power.height; angle: (1 - power.pop) * -18 }
                                ]

                                Connections {
                                    target: root
                                    function onShownChanged() {
                                        if (root.shown) {
                                            fall.stop();
                                            rise.restart();
                                        } else {
                                            rise.stop();
                                            fall.restart();
                                        }
                                    }
                                }
                                SequentialAnimation {
                                    id: rise
                                    PropertyAction { target: power; property: "pop"; value: 0 }
                                    PauseAnimation { duration: 60 + power.index * 55 }
                                    NumberAnimation { target: power; property: "pop"; to: 1; duration: 420; easing.type: Easing.OutBack; easing.overshoot: 2.4 }
                                }
                                SequentialAnimation {
                                    id: fall
                                    PauseAnimation { duration: (root.actions.length - 1 - power.index) * 24 }
                                    NumberAnimation { target: power; property: "pop"; to: 0; duration: 220; easing.type: Easing.InBack; easing.overshoot: 1.6 }
                                }

                                effect: modelData.id
                                fired: root.fired === modelData.id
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
                        text: I18n.t("← →  seç  ·  Enter  uygula  ·  Esc  kapat", "← →  select  ·  Enter  apply  ·  Esc  close")
                        font.pixelSize: 12
                        color: Theme.on_surface_variant
                    }
                }
            }
        }
    }
}
