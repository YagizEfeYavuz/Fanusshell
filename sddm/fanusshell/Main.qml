// Fanusshell SDDM teması. `sddm`, `userModel`, `sessionModel`, `keyboard` ve
// `config` nesnelerini SDDM sağlar.
import QtQuick

Rectangle {
    id: root

    width: 1366
    height: 768
    // Dil, kurulum sırasında theme.conf.user'a yazılır.
    readonly property bool english: config.lang === "en"
    function t(tr, en) { return english ? en : tr; }

    color: config.surface

    // Büyük ekranlarda her şey orantılı büyür (tasarım tabanı 1366x768).
    readonly property real unit: Math.max(1, Math.min(width / 1366, height / 768))

    readonly property color ink: config.onSurface
    readonly property color inkSoft: config.onSurfaceVariant
    readonly property color accent: config.primary
    readonly property color glassTint: Qt.alpha(config.surface, 0.55)

    property int userIndex: Math.max(0, userModel.lastIndex)
    property int sessionIndex: Math.max(0, sessionModel.lastIndex)
    property bool busy: false
    property bool failed: false
    property bool sessionsOpen: false
    property date now: new Date()

    readonly property var user: users.count > userIndex ? users.objectAt(userIndex) : null
    readonly property var session: sessions.count > sessionIndex ? sessions.objectAt(sessionIndex) : null

    function login() {
        if (busy || !user)
            return;
        busy = true;
        failed = false;
        sddm.login(user.name, password.text, sessionIndex);
    }

    Instantiator {
        id: users
        model: userModel
        delegate: QtObject {
            required property string name
            required property string realName
            required property string icon
        }
    }

    Instantiator {
        id: sessions
        model: sessionModel
        delegate: QtObject {
            required property string name
        }
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.busy = false;
            root.failed = true;
            shake.restart();
            password.selectAll();
        }
        function onLoginSucceeded() { root.busy = true; }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    Item {
        id: stage
        width: root.width / root.unit
        height: root.height / root.unit
        scale: root.unit
        transformOrigin: Item.TopLeft

        Image {
            id: wallpaper
            anchors.fill: parent
            source: config.background ? Qt.resolvedUrl(config.background) : ""
            fillMode: Image.PreserveAspectCrop
        }

        // Saatin arkası koyulaşır; parlak duvar kağıdında da okunur.
        Rectangle {
            width: 760
            height: parent.height
            // Yumuşak geçiş: kenar çizgisi görünmesin diye çok duraklı.
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.00; color: Qt.alpha(config.surface, 0.80) }
                GradientStop { position: 0.25; color: Qt.alpha(config.surface, 0.60) }
                GradientStop { position: 0.50; color: Qt.alpha(config.surface, 0.30) }
                GradientStop { position: 0.75; color: Qt.alpha(config.surface, 0.09) }
                GradientStop { position: 1.00; color: Qt.alpha(config.surface, 0) }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.sessionsOpen = false;
                password.forceActiveFocus();
            }
        }

        // Masaüstü saatiyle aynı dil: saat kalın ve renkli, dakika ince.
        Column {
            x: 72
            y: 64
            spacing: -34

            Text {
                text: Qt.formatDateTime(root.now, "HH")
                font.family: "Rubik"
                font.pixelSize: 184
                font.weight: Font.Bold
                color: root.accent
            }

            Text {
                text: Qt.formatDateTime(root.now, "mm")
                font.family: "Rubik"
                font.pixelSize: 184
                font.weight: Font.Light
                color: root.ink
            }

            Text {
                topPadding: 52
                leftPadding: 6
                text: root.now.toLocaleDateString(Qt.locale(root.english ? "en_US" : "tr_TR"), root.english ? "dddd, MMMM d" : "d MMMM dddd")
                font.family: "Rubik"
                font.pixelSize: 24
                color: root.inkSoft
            }
        }

        // Giriş alanı: açılışta aşağıdan yükselen tek animasyon.
        property real rise: 0
        NumberAnimation on rise {
            from: 0
            to: 1
            duration: 600
            easing.type: Easing.OutCubic
        }

        Glass {
            id: card
            backdrop: wallpaper
            tint: root.glassTint
            width: 420
            height: 216
            x: (stage.width - width) / 2
            y: stage.height - height - 40 + (1 - stage.rise) * 50
            radius: 44
            opacity: stage.rise

            Rectangle {
                id: avatar
                anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 22 }
                width: 64
                height: 64
                radius: 22
                color: root.accent

                // SDDM'in hazır yüz resmi yerine baş harf gösterilir.
                readonly property bool hasFace: root.user !== null && root.user.icon.indexOf("/usr/share/sddm/faces/") === -1

                Text {
                    anchors.centerIn: parent
                    visible: !avatar.hasFace
                    text: root.user ? (root.user.realName || root.user.name).charAt(0).toLocaleUpperCase() : ""
                    font.family: "Rubik"
                    font.pixelSize: 30
                    font.weight: Font.Medium
                    color: config.onPrimary
                }

                Image {
                    anchors { fill: parent; margins: 4 }
                    visible: avatar.hasFace
                    source: avatar.hasFace ? root.user.icon : ""
                    fillMode: Image.PreserveAspectCrop
                }
            }

            Text {
                id: userName
                anchors { horizontalCenter: parent.horizontalCenter; top: avatar.bottom; topMargin: 8 }
                text: root.user ? (root.user.realName || root.user.name) : ""
                font.family: "Rubik"
                font.pixelSize: 17
                font.weight: Font.Medium
                color: root.ink

                // Birden fazla kullanıcı varsa tıklayınca sıradakine geç.
                MouseArea {
                    anchors.fill: parent
                    enabled: users.count > 1
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: {
                        root.userIndex = (root.userIndex + 1) % users.count;
                        password.text = "";
                        root.failed = false;
                        password.forceActiveFocus();
                    }
                }
            }

            Rectangle {
                id: field
                anchors { horizontalCenter: parent.horizontalCenter }
                anchors.horizontalCenterOffset: 0
                y: 138
                width: 372
                height: 56
                radius: 28
                color: Qt.alpha(config.onSurface, 0.09)
                border.width: 2
                border.color: root.failed ? config.error : password.activeFocus ? Qt.alpha(root.accent, 0.7) : "transparent"

                SequentialAnimation {
                    id: shake
                    NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: -14; duration: 50 }
                    NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: 12; duration: 70 }
                    NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: -8; duration: 70 }
                    NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: 5; duration: 60 }
                    NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: 0; duration: 60 }
                }

                // Yazılanı alır ama göstermez; görünen şekillerdir.
                TextInput {
                    id: password
                    width: 1
                    height: 1
                    opacity: 0
                    echoMode: TextInput.Password
                    focus: true
                    readOnly: root.busy
                    onAccepted: root.login()
                    onTextEdited: root.failed = false
                    onLengthChanged: {
                        while (shapes.count < length)
                            shapes.append({});
                        while (shapes.count > length)
                            shapes.remove(shapes.count - 1);
                    }
                    Keys.onEscapePressed: {
                        text = "";
                        root.sessionsOpen = false;
                    }
                }

                ListModel { id: shapes }

                Text {
                    x: 24
                    anchors.verticalCenter: parent.verticalCenter
                    visible: password.length === 0
                    text: root.t("Parola", "Password")
                    font.family: "Rubik"
                    font.pixelSize: 16
                    color: root.inkSoft
                }

                Item {
                    id: viewport
                    anchors { fill: parent; leftMargin: 22; rightMargin: 62 }
                    clip: true

                    Row {
                        // Sığmayınca sola kayar, son yazılan hep görünür.
                        x: Math.min(0, viewport.width - width)
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 7
                        opacity: root.busy ? 0.45 : 1

                        Repeater {
                            model: shapes

                            PassShape {
                                required property int index
                                kind: index
                                fill: root.failed ? config.error : root.accent
                            }
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: password.forceActiveFocus()
                }

                Rectangle {
                    anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
                    width: 44
                    height: 44
                    radius: password.length > 0 ? 16 : 22
                    color: password.length > 0 ? root.accent : Qt.alpha(config.onSurface, 0.10)
                    Behavior on radius { NumberAnimation { duration: 180 } }

                    Text {
                        id: arrow
                        anchors.centerIn: parent
                        text: root.busy ? "progress_activity" : "arrow_forward"
                        font.family: "Material Symbols Rounded"
                        font.pixelSize: 24
                        color: password.length > 0 ? config.onPrimary : root.inkSoft

                        RotationAnimation on rotation {
                            running: root.busy
                            from: 0
                            to: 360
                            duration: 800
                            loops: Animation.Infinite
                            onStopped: arrow.rotation = 0
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.login()
                    }
                }
            }
        }

        // Kartın üstündeki uyarı.
        Rectangle {
            anchors { horizontalCenter: card.horizontalCenter; bottom: card.top; bottomMargin: 10 }
            visible: warning.text !== ""
            width: warning.width + 32
            height: 34
            radius: 17
            color: Qt.alpha(config.surface, 0.9)

            Text {
                id: warning
                anchors.centerIn: parent
                text: root.failed ? root.t("Parola yanlış. Tekrar dene.", "Wrong password. Try again.") : (keyboard.capsLock ? root.t("Caps Lock açık", "Caps Lock is on") : "")
                font.family: "Rubik"
                font.pixelSize: 14
                color: root.failed ? config.error : root.ink
            }
        }

        // Oturum seçici (sol alt).
        Glass {
            id: sessionPill
            backdrop: wallpaper
            tint: root.glassTint
            x: 32
            y: stage.height - height - 40
            width: sessionRow.width + 40
            height: 52
            activeFocusOnTab: true
            Keys.onReturnPressed: root.sessionsOpen = !root.sessionsOpen
            Keys.onSpacePressed: root.sessionsOpen = !root.sessionsOpen
            edge: activeFocus ? root.accent : Qt.rgba(1, 1, 1, 0.10)

            Row {
                id: sessionRow
                anchors.centerIn: parent
                spacing: 8

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "desktop_windows"
                    font.family: "Material Symbols Rounded"
                    font.pixelSize: 22
                    color: root.accent
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.session ? root.session.name : ""
                    font.family: "Rubik"
                    font.pixelSize: 14
                    color: root.ink
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.sessionsOpen ? "expand_more" : "expand_less"
                    font.family: "Material Symbols Rounded"
                    font.pixelSize: 20
                    color: root.inkSoft
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.sessionsOpen = !root.sessionsOpen
            }
        }

        Rectangle {
            visible: root.sessionsOpen
            x: sessionPill.x
            y: sessionPill.y - height - 8
            width: 240
            height: sessionList.height + 16
            radius: 24
            color: Qt.alpha(config.surface, 0.94)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.10)

            Column {
                id: sessionList
                x: 8
                y: 8
                width: parent.width - 16

                Repeater {
                    model: sessionModel

                    Rectangle {
                        id: entry
                        required property int index
                        required property string name
                        readonly property bool current: index === root.sessionIndex

                        function choose() {
                            root.sessionIndex = index;
                            root.sessionsOpen = false;
                            password.forceActiveFocus();
                        }

                        width: sessionList.width
                        height: 40
                        radius: 20
                        color: current ? config.secondaryContainer : entryArea.containsMouse || activeFocus ? Qt.alpha(config.onSurface, 0.08) : "transparent"
                        activeFocusOnTab: true
                        Keys.onReturnPressed: choose()
                        Keys.onSpacePressed: choose()

                        Text {
                            x: 16
                            width: parent.width - 32
                            anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideRight
                            text: entry.name
                            font.family: "Rubik"
                            font.pixelSize: 14
                            color: entry.current ? config.onSecondaryContainer : root.ink
                        }

                        MouseArea {
                            id: entryArea
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: entry.choose()
                        }
                    }
                }
            }
        }

        // Güç düğmeleri (sağ alt).
        Row {
            anchors { right: parent.right; bottom: parent.bottom; rightMargin: 32; bottomMargin: 40 }
            spacing: 10

            Repeater {
                model: [
                    { icon: "bedtime", label: root.t("Uyku", "Sleep"), can: sddm.canSuspend, run: () => sddm.suspend() },
                    { icon: "restart_alt", label: root.t("Yeniden başlat", "Restart"), can: sddm.canReboot, run: () => sddm.reboot() },
                    { icon: "power_settings_new", label: root.t("Kapat", "Shut down"), can: sddm.canPowerOff, run: () => sddm.powerOff() }
                ]

                IconButton {
                    required property var modelData
                    visible: modelData.can
                    icon: modelData.icon
                    label: modelData.label
                    ink: root.ink
                    accent: root.accent
                    onAccent: config.onPrimary
                    base: root.glassTint
                    onClicked: modelData.run()
                }
            }
        }

        // Klavye düzeni (sağ üst): parola yanlış düzenle yazılmasın diye.
        IconButton {
            anchors { right: parent.right; top: parent.top; margins: 32 }
            visible: keyboard.layouts.length > 1
            icon: "keyboard"
            label: ""
            ink: root.ink
            accent: root.accent
            onAccent: config.onPrimary
            base: root.glassTint
            width: 92
            onClicked: keyboard.currentLayout = (keyboard.currentLayout + 1) % keyboard.layouts.length
        }

        Text {
            anchors { right: parent.right; top: parent.top; rightMargin: 44; topMargin: 48 }
            visible: keyboard.layouts.length > 0
            text: keyboard.layouts.length > 0 ? keyboard.layouts[keyboard.currentLayout].shortName.toUpperCase() : ""
            font.family: "Rubik"
            font.pixelSize: 14
            color: root.ink
        }
    }

    Component.onCompleted: password.forceActiveFocus()
}
