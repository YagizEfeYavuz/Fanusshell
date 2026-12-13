// Masaüstü widget katmanı: duvar kağıdının üstünde, pencerelerin altında.
//   qs ipc -c fishy call widgets toggle <kimlik> | reset | city <ad>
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
                // Üstte dinamik adaya, altta dock'a yer bırak.
                for (let x = 24; x + who.width <= width - 16; x += 24)
                    for (let y = 48; y + who.height <= height - 100; y += 24)
                        if (!taken.some(t => x < t.x + t.w + gap && x + who.width + gap > t.x
                                && y < t.y + t.h + gap && y + who.height + gap > t.y))
                            return { x: x, y: y };
                // Boş yer kalmadıysa ortaya, üst üste binmesin diye kaydırarak.
                const shift = taken.length * 18;
                return { x: (width - who.width) / 2 + shift % 120, y: (height - who.height) / 2 + shift % 90 };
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
            WlrLayershell.namespace: "fishy:widgets"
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
