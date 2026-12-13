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

        Repeater {
            model: Notifs.popups

            NotificationCard {
                id: toast
                required property var modelData
                notification: modelData
                width: stack.width
                onActivated: Notifs.hidePopup(modelData)

                Timer {
                    running: toast.modelData.urgency !== NotificationUrgency.Critical
                    interval: 6000
                    onTriggered: Notifs.hidePopup(toast.modelData)
                }
            }
        }
    }
}
