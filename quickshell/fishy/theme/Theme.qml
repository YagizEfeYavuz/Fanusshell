// Material You paleti. matugen'in yazdığı colors.json'u izler; duvar kağıdı
// değişince shell yeniden başlamadan renkler güncellenir.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    readonly property color primary: palette.primary
    readonly property color on_primary: palette.on_primary
    readonly property color primary_container: palette.primary_container
    readonly property color on_primary_container: palette.on_primary_container
    readonly property color error_container: palette.error_container
    readonly property color on_error_container: palette.on_error_container
    readonly property color surface: palette.surface
    readonly property color on_surface: palette.on_surface
    readonly property color on_surface_variant: palette.on_surface_variant
    readonly property color surface_container: palette.surface_container
    readonly property color surface_container_high: palette.surface_container_high
    readonly property color outline_variant: palette.outline_variant
    readonly property color scrim: palette.scrim

    FileView {
        path: Quickshell.env("HOME") + "/.local/state/fishy/colors.json"
        watchChanges: true
        onFileChanged: reload()

        // JSON anahtarları bu özelliklere eşlenir; dosya yoksa varsayılanlar kalır.
        JsonAdapter {
            id: palette
            property string primary: "#d0bcff"
            property string on_primary: "#381e72"
            property string primary_container: "#4f378b"
            property string on_primary_container: "#eaddff"
            property string error_container: "#8c1d18"
            property string on_error_container: "#f9dedc"
            property string surface: "#141218"
            property string on_surface: "#e6e0e9"
            property string on_surface_variant: "#cac4d0"
            property string surface_container: "#211f26"
            property string surface_container_high: "#2b2930"
            property string outline_variant: "#49454f"
            property string scrim: "#000000"
        }
    }
}
