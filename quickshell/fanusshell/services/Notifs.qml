// Bildirim sunucusu: notify-send ve uygulamalar buraya gelir.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root

    property bool dnd: false      // rahatsız etme: balon gösterme
    property var popups: []       // ekranda balon olarak duranlar
    readonly property var list: server.trackedNotifications.values // geçmiş

    function hidePopup(n) {
        popups = popups.filter(p => p !== n);
    }

    function clear() {
        popups = [];
        list.slice().forEach(n => n.dismiss());
    }

    NotificationServer {
        id: server
        keepOnReload: true
        actionsSupported: true
        bodySupported: true
        imageSupported: true

        onNotification: n => {
            n.tracked = true;
            n.closed.connect(() => root.hidePopup(n));
            if (!root.dnd || n.urgency === NotificationUrgency.Critical)
                root.popups = [n, ...root.popups].slice(0, 4);
        }
    }
}
