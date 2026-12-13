// Sağ üstte kısa süreli bildirim balonları (üst ortadaki adaya dokunmaz).
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import qs.services

PanelWindow {
    id: window

    // Son balon kayıp gidene kadar pencere açık kalmalı. Açıklık bir bağlama değil:
    // liste boşalınca pencere bir an bile gizlenirse çıkış animasyonu oynamıyor.
    property bool open: false
    visible: open
    Component.onCompleted: sync()

    function sync() {
        if (Notifs.popups.length > 0) {
            linger.stop();
            open = true;
        } else {
            linger.restart();
        }
    }
    color: "transparent"
    anchors { top: true; right: true }
    implicitWidth: 372
    implicitHeight: 700 // sabit: giden kart, pencere küçülünce kırpılmasın
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "fanusshell:toast"
    mask: Region { y: 12; width: stack.width; height: stack.contentHeight }

    Timer {
        id: linger
        interval: 600
        onTriggered: window.open = false
    }

    Connections {
        target: Notifs
        function onPopupsChanged() { window.sync(); }
    }

    // ListView: süre dolsa da, uygulama kapatsa da aynı çıkış animasyonu oynar.
    ListView {
        id: stack
        y: 12
        width: 360
        height: parent.height - 12
        spacing: 8
        interactive: false
        // ScriptModel yalnızca değişeni ekler/siler; eskiler yeniden canlanmaz.
        model: ScriptModel { values: Notifs.popups }

        remove: Transition {
            NumberAnimation { property: "x"; to: 380; duration: 320; easing.type: Easing.InBack; easing.overshoot: 1.2 }
            NumberAnimation { property: "opacity"; to: 0; duration: 320; easing.type: Easing.InCubic }
        }
        displaced: Transition {
            NumberAnimation { property: "y"; duration: 320; easing.type: Easing.OutCubic }
            NumberAnimation { property: "opacity"; to: 1; duration: 160 }
        }

        delegate: NotificationCard {
            id: toast
            required property var modelData
            notification: modelData
            width: stack.width
            onActivated: Notifs.hidePopup(modelData)

            transform: Translate { id: enter; x: 380 }
            Component.onCompleted: slide.start()
            NumberAnimation {
                id: slide
                target: enter; property: "x"; to: 0
                duration: 420; easing.type: Easing.OutBack; easing.overshoot: 0.9
            }

            Timer {
                running: toast.modelData.urgency !== NotificationUrgency.Critical
                // Fanusshell kendi süresini verebilir (kayıt başlamadan kaybolan uyarı).
                interval: toast.modelData.appName === "Fanusshell" && toast.modelData.expireTimeout > 0
                    ? toast.modelData.expireTimeout : 6000
                onTriggered: Notifs.hidePopup(toast.modelData)
            }
        }
    }
}
