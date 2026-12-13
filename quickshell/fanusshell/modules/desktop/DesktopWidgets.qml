// Masaüstü widget katmanı: duvar kağıdının üstünde, pencerelerin altında.
//   qs ipc -c fanusshell call widgets toggle <kimlik> | reset | city <ad> | timer <dakika>
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.services

Scope {
    IpcHandler {
        target: "widgets"
        function toggle(id: string): void { Widgets.toggle(id); }
        function reset(): void { Widgets.resetLayout(); }
        function city(name: string): void { Widgets.setCity(name); }
        function timer(minutes: int): void {
            if (minutes > 0) {
                Widgets.timerSet(minutes);
                Widgets.timerToggle();
            }
        }
        function isOn(id: string): bool { return Widgets.isOn(id); }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: surface
            required property var modelData
            screen: modelData

            property var hitboxes: []

            // Başka widget'a binmeyen ilk yer (soldan sağa, sütun sütun).
            function freeSpot(who) {
                const taken = [];
                for (let i = 0; i < frames.count; i++) {
                    const f = frames.itemAt(i);
                    if (f && f !== who && f.placed && f.on)
                        taken.push({ x: f.targetX, y: f.targetY, w: f.width, h: f.height });
                }
                const gap = 12;
                // Üstte dinamik adaya, altta dock'a yer bırak. Boş yer kalmadıysa
                // en az üst üste bindiren nokta seçilir.
                let best = { x: 24, y: 48 }, least = Infinity;
                for (let x = 24; x + who.width <= width - 16; x += 24) {
                    for (let y = 48; y + who.height <= height - 100; y += 24) {
                        let covered = 0;
                        for (const t of taken) {
                            const w = Math.min(x + who.width + gap, t.x + t.w + gap) - Math.max(x, t.x);
                            const h = Math.min(y + who.height + gap, t.y + t.h + gap) - Math.max(y, t.y);
                            if (w > 0 && h > 0)
                                covered += w * h;
                        }
                        if (covered === 0)
                            return { x: x, y: y };
                        if (covered < least) {
                            least = covered;
                            best = { x: x, y: y };
                        }
                    }
                }
                return best;
            }

            function placeAll() {
                // Önce yeri kayıtlı olanlar, sonra boşluk arayanlar.
                const all = [];
                for (let i = 0; i < frames.count; i++)
                    all.push(frames.itemAt(i));
                all.sort((a, b) => (Widgets.position(a.key) ? 0 : 1) - (Widgets.position(b.key) ? 0 : 1));
                all.forEach(f => f.place());
            }

            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.namespace: "fanusshell:widgets"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand // not yazabilmek için
            mask: Region { regions: surface.hitboxes } // yalnızca widget'lar tıklanır

            onWidthChanged: Qt.callLater(placeAll)
            onHeightChanged: Qt.callLater(placeAll)

            Connections {
                target: Widgets
                function onLayoutSerialChanged() {
                    for (let i = 0; i < frames.count; i++)
                        frames.itemAt(i).placed = false;
                    Qt.callLater(surface.placeAll);
                }
            }

            Item {
                anchors.fill: parent

                Repeater {
                    id: frames
                    model: Widgets.catalog
                    onItemAdded: (i, item) => surface.hitboxes = surface.hitboxes.concat([item.hitbox])

                    WidgetFrame {
                        board: surface
                    }
                }
            }
        }
    }
}
