import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme

Page {
    id: page
    title: "Görünüm"

    readonly property string fishy: Quickshell.env("HOME") + "/.local/bin/fishy"
    property var wallpapers: []
    property var look: ({})

    Process {
        id: listing
        command: [page.fishy, "wallpaper", "list"]
        running: true
        stdout: StdioCollector { onStreamFinished: page.wallpapers = JSON.parse(text || "[]") }
    }

    Process {
        command: [page.fishy, "look"]
        running: true
        stdout: StdioCollector { onStreamFinished: page.look = JSON.parse(text || "{}") }
    }

    // Uygulama birkaç saniye sürebilir; bitince listedeki seçimi tazele.
    Process {
        id: apply
        onExited: listing.running = true
    }

    function setWallpaper(w) {
        if (apply.running)
            return;
        apply.command = w.kind === "wpe" ? [fishy, "wallpaper", "wpe", w.id] : [fishy, "wallpaper", w.path];
        apply.running = true;
    }

    function setLook(key, value) {
        look = Object.assign({}, look, { [key]: value });
        Quickshell.execDetached([fishy, "look", key, String(value)]);
    }

    Text {
        text: apply.running ? "Uygulanıyor, renkler yenileniyor…" : "Duvar kağıdı"
        font.pixelSize: 14
        color: Theme.on_surface_variant
    }

    Grid {
        id: grid
        columns: 3
        spacing: 10

        Repeater {
            model: page.wallpapers

            Rectangle {
                id: tile
                required property var modelData

                width: (page.width - 2 * grid.spacing) / 3
                height: width * 0.6
                radius: 20
                color: Theme.surface_container
                border.width: modelData.current ? 3 : 0
                border.color: Theme.primary

                Image {
                    anchors { fill: parent; margins: 6 }
                    source: "file://" + tile.modelData.preview
                    sourceSize.width: 320
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    clip: true
                }

                Rectangle {
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 6 }
                    height: 24
                    color: Qt.alpha(Theme.surface, 0.82)

                    Text {
                        anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                        text: tile.modelData.title
                        font.pixelSize: 11
                        color: Theme.on_surface
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: page.setWallpaper(tile.modelData)
                }
            }
        }
    }

    Text {
        text: "Pencere stili"
        font.pixelSize: 14
        color: Theme.on_surface_variant
    }

    component LookSlider: MSlider {
        property string key
        property int max
        readonly property int current: page.look[key] ?? 0
        value: current / max
        valueText: Math.round(shown * max) + " px"
        onReleased: v => page.setLook(key, Math.round(v * max))
    }

    Card {
        LookSlider { label: "Köşe yuvarlaklığı"; icon: "rounded_corner"; key: "rounding"; max: 30 }
        LookSlider { label: "Dış boşluk"; icon: "open_in_full"; key: "gaps_out"; max: 40 }
        LookSlider { label: "Üst boşluk (dinamik ada için)"; icon: "vertical_align_top"; key: "top_space"; max: 60 }
        LookSlider { label: "Pencereler arası boşluk"; icon: "width"; key: "gaps_in"; max: 20 }
        LookSlider { label: "Kenarlık kalınlığı"; icon: "border_style"; key: "border_size"; max: 6 }
    }

    Card {
        SettingRow {
            icon: "blur_on"
            title: "Bulanıklık"
            subtitle: "Kapatmak zayıf ekran kartında akıcılığı artırır"
            MSwitch {
                checked: page.look.blur ?? true
                onToggled: page.setLook("blur", !checked)
            }
        }
        SettingRow {
            icon: "animation"
            title: "Animasyonlar"
            MSwitch {
                checked: page.look.animations ?? true
                onToggled: page.setLook("animations", !checked)
            }
        }
    }
}
