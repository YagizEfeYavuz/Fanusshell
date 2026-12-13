// Kilit ekranının görünümü. Giriş ekranıyla (sddm/fanusshell) aynı düzen.
// Giriş: yuvarlak bir kilit belirir, giriş kartına dönüşür; saat soldan kayar.
// Çıkış: kart yeniden daireye toplanır, kilit açılır ve uzaklaşır.
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import qs.theme
import qs.services

Item {
    id: view

    required property var auth

    // 0..1 animasyon değerleri
    property real pop: 0   // daire belirir
    property real morph: 0 // daire -> kart
    property real slide: 0 // saat ve arka plan
    property real gone: 0  // çıkışta uzaklaşma

    property string realName: Quickshell.env("USER") ?? ""
    property date now: new Date()

    readonly property var emphasized: [0.05, 0.7, 0.1, 1.0, 1, 1]

    Component.onCompleted: {
        enter.start();
        input.forceActiveFocus();
    }

    ParallelAnimation {
        id: enter
        NumberAnimation { target: view; property: "slide"; to: 1; duration: 700; easing.type: Easing.OutCubic }
        SequentialAnimation {
            NumberAnimation { target: view; property: "pop"; to: 1; duration: 280; easing.type: Easing.OutBack; easing.overshoot: 2 }
            PauseAnimation { duration: 120 }
            NumberAnimation { target: view; property: "morph"; to: 1; duration: 460; easing.type: Easing.BezierSpline; easing.bezierCurve: view.emphasized }
        }
    }

    ParallelAnimation {
        id: leave
        NumberAnimation { target: view; property: "morph"; to: 0; duration: 280; easing.type: Easing.InOutCubic }
        SequentialAnimation {
            PauseAnimation { duration: 160 }
            ParallelAnimation {
                NumberAnimation { target: view; property: "slide"; to: 0; duration: 340; easing.type: Easing.InCubic }
                NumberAnimation { target: view; property: "gone"; to: 1; duration: 340; easing.type: Easing.InCubic }
            }
        }
    }

    Connections {
        target: view.auth
        function onUnlockingChanged() {
            if (view.auth.unlocking) {
                enter.stop();
                leave.start();
            }
        }
        function onWrong() {
            shake.restart();
            input.selectAll();
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: view.now = new Date()
    }

    Process {
        running: true
        command: ["sh", "-c", 'getent passwd "$USER" | cut -d: -f5 | cut -d, -f1']
        stdout: StdioCollector {
            onStreamFinished: if (text.trim() !== "") view.realName = text.trim()
        }
    }

    // --- Arka plan: masaüstüyle aynı resimden başlayıp bulanıklaşır ---
    Rectangle {
        anchors.fill: parent
        color: Theme.surface
    }

    Image {
        id: wallpaper
        anchors.fill: parent
        source: Quickshell.env("FANUSSHELL_LOCK_WALLPAPER") ? "file://" + Quickshell.env("FANUSSHELL_LOCK_WALLPAPER") : ""
        fillMode: Image.PreserveAspectCrop
        visible: false
    }

    MultiEffect {
        anchors.fill: parent
        source: wallpaper
        autoPaddingEnabled: false
        blurEnabled: true
        blur: 0.4 * view.slide
        blurMax: 48
        scale: 1 + 0.06 * view.slide
    }

    // Karartma: koyu tonları ezmeden duvar kağıdını geri plana iter.
    Rectangle {
        anchors.fill: parent
        color: Qt.alpha(Theme.surface, 0.32 * view.slide)
    }

    MouseArea {
        anchors.fill: parent
        onClicked: input.forceActiveFocus()
    }

    // --- Saat (solda) ---
    Column {
        x: 72 - (1 - view.slide) * 160
        y: 64
        spacing: -34
        opacity: view.slide

        Text {
            text: Qt.formatDateTime(view.now, "HH")
            font.family: "Rubik"
            font.pixelSize: 184
            font.weight: Font.Bold
            color: Theme.primary
        }

        Text {
            // Dakika saatten biraz geride gelir.
            transform: Translate { x: -(1 - view.slide) * 90 }
            text: Qt.formatDateTime(view.now, "mm")
            font.family: "Rubik"
            font.pixelSize: 184
            font.weight: Font.Light
            color: Theme.on_surface
        }

        Text {
            topPadding: 52
            leftPadding: 6
            text: view.now.toLocaleDateString(I18n.locale, I18n.dayFormat)
            font.family: "Rubik"
            font.pixelSize: 24
            color: Theme.on_surface_variant
        }
    }

    Text {
        anchors { right: parent.right; top: parent.top; margins: 32 }
        visible: UPower.displayDevice?.isLaptopBattery ?? false
        opacity: view.slide
        text: I18n.t("Pil ", "Battery ") + I18n.percent(Math.round((UPower.displayDevice?.percentage ?? 0) * 100))
        font.family: "Rubik"
        font.pixelSize: 15
        color: Theme.on_surface
    }

    // --- Daireden karta dönüşen giriş alanı ---
    Rectangle {
        id: card

        width: 96 + (420 - 96) * view.morph
        height: 96 + (216 - 96) * view.morph
        x: (parent.width - width) / 2
        // Daire ortada doğar, kart altta durur.
        y: (parent.height / 2 - 48) * (1 - view.morph) + (parent.height - 256) * view.morph - view.gone * 90
        radius: 48 - 4 * view.morph
        color: Qt.alpha(Theme.surface_container, 0.72)
        border.width: 1
        border.color: Theme.glassEdge
        scale: view.pop * (1 + view.gone * 0.35)
        opacity: 1 - view.gone
        clip: true

        Text {
            anchors.centerIn: parent
            opacity: Math.max(0, 1 - view.morph * 2.5)
            text: view.auth.unlocking ? "lock_open" : "lock"
            font.family: "Material Symbols Rounded"
            font.pixelSize: 42
            color: Theme.primary
        }

        // Kartın içeriği dönüşümün sonunda belirir.
        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            y: (1 - view.morph) * 30
            width: 420
            height: 216
            opacity: Math.max(0, (view.morph - 0.6) / 0.4)

            Rectangle {
                id: avatar
                anchors.horizontalCenter: parent.horizontalCenter
                y: 22
                width: 64
                height: 64
                radius: 22
                color: Theme.primary

                Text {
                    anchors.centerIn: parent
                    text: view.realName.charAt(0).toLocaleUpperCase()
                    font.family: "Rubik"
                    font.pixelSize: 30
                    font.weight: Font.Medium
                    color: Theme.on_primary
                }
            }

            Text {
                anchors { horizontalCenter: parent.horizontalCenter; top: avatar.bottom; topMargin: 8 }
                text: view.realName
                font.family: "Rubik"
                font.pixelSize: 17
                font.weight: Font.Medium
                color: Theme.on_surface
            }

            Rectangle {
                id: field
                anchors.horizontalCenter: parent.horizontalCenter
                y: 138
                width: 372
                height: 56
                radius: 28
                color: Qt.alpha(Theme.on_surface, 0.09)
                border.width: 2
                border.color: view.auth.failed ? Theme.error : Qt.alpha(Theme.primary, 0.7)

                SequentialAnimation {
                    id: shake
                    NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: -14; duration: 50 }
                    NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: 12; duration: 70 }
                    NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: -8; duration: 70 }
                    NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: 5; duration: 60 }
                    NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: 0; duration: 60 }
                }

                TextInput {
                    id: input
                    width: 1
                    height: 1
                    opacity: 0
                    focus: true
                    echoMode: TextInput.Password
                    inputMethodHints: Qt.ImhSensitiveData
                    readOnly: view.auth.busy || view.auth.unlocking
                    onAccepted: view.auth.submit(text)
                    onTextEdited: view.auth.failed = false
                    onLengthChanged: {
                        while (shapes.count < length)
                            shapes.append({});
                        while (shapes.count > length)
                            shapes.remove(shapes.count - 1);
                    }
                    Keys.onEscapePressed: {
                        if (view.auth.preview)
                            Qt.quit();
                        else
                            text = "";
                    }
                }

                ListModel { id: shapes }

                Text {
                    x: 24
                    anchors.verticalCenter: parent.verticalCenter
                    visible: input.length === 0
                    text: I18n.t("Parola", "Password")
                    font.family: "Rubik"
                    font.pixelSize: 16
                    color: Theme.on_surface_variant
                }

                Item {
                    id: dots
                    anchors { fill: parent; leftMargin: 22; rightMargin: 62 }
                    clip: true

                    Row {
                        x: Math.min(0, dots.width - width)
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 7
                        opacity: view.auth.busy ? 0.45 : 1

                        Repeater {
                            model: shapes

                            PassShape {
                                required property int index
                                kind: index
                                fill: view.auth.failed ? Theme.error : Theme.primary
                            }
                        }
                    }
                }

                Rectangle {
                    anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
                    width: 44
                    height: 44
                    radius: input.length > 0 ? 16 : 22
                    color: input.length > 0 ? Theme.primary : Qt.alpha(Theme.on_surface, 0.10)
                    Behavior on radius { NumberAnimation { duration: 180 } }

                    Text {
                        id: arrow
                        anchors.centerIn: parent
                        text: view.auth.busy ? "progress_activity" : "arrow_forward"
                        font.family: "Material Symbols Rounded"
                        font.pixelSize: 24
                        color: input.length > 0 ? Theme.on_primary : Theme.on_surface_variant

                        RotationAnimation on rotation {
                            running: view.auth.busy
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
                        onClicked: view.auth.submit(input.text)
                    }
                }
            }
        }
    }

    Rectangle {
        anchors { horizontalCenter: card.horizontalCenter; bottom: card.top; bottomMargin: 10 }
        visible: view.auth.failed
        width: warning.width + 32
        height: 34
        radius: 17
        color: Qt.alpha(Theme.surface, 0.9)

        Text {
            id: warning
            anchors.centerIn: parent
            text: I18n.t("Parola yanlış. Tekrar dene.", "Wrong password. Try again.")
            font.family: "Rubik"
            font.pixelSize: 14
            color: Theme.error
        }
    }

    // Emniyet kapısı: bu ekranda bir sorun olursa klasik kilide geçilir.
    Text {
        anchors { right: parent.right; bottom: parent.bottom; margins: 28 }
        opacity: view.slide * (classic.containsMouse ? 1 : 0.6)
        text: I18n.t("Sorun mu var? Klasik kilit", "Trouble? Classic lock")
        font.family: "Rubik"
        font.pixelSize: 13
        color: Theme.on_surface

        MouseArea {
            id: classic
            anchors.fill: parent
            anchors.margins: -8
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: view.auth.fallback()
        }
    }
}
