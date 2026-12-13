// Sağ üstte kısa süreli bildirim balonları (üst ortadaki adaya dokunmaz).
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import qs.services

PanelWindow {
    id: window

    visible: Notifs.popups.length > 0
    color: "transparent"
    anchors { top: true; right: true }
    implicitWidth: 372
    implicitHeight: Math.max(1, stack.height + 24)
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "fishy:toast"
    mask: Region { item: stack }

    Column {
        id: stack
        x: 0
        y: 12
        width: 360
        spacing: 8

        move: Transition {
            NumberAnimation { properties: "y"; duration: 320; easing.type: Easing.OutCubic }
        }

        Repeater {
            // ScriptModel yalnızca değişeni ekler/siler; eskiler yeniden canlanmaz.
            model: ScriptModel { values: Notifs.popups }

            NotificationCard {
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
                    interval: 6000
                    onTriggered: Notifs.hidePopup(toast.modelData)
                }
            }
        }
    }
}
