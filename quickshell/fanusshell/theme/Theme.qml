// Material You paleti. matugen'in yazdığı colors.json'u izler; duvar kağıdı
// değişince shell yeniden başlamadan renkler güncellenir.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: theme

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
    readonly property color secondary_container: palette.secondary_container
    readonly property color on_secondary_container: palette.on_secondary_container
    readonly property color surface_container_highest: palette.surface_container_highest
    readonly property color outline: palette.outline
    readonly property color error: palette.error
    readonly property color scrim: palette.scrim

    // Ayarlardaki "Bulanıklık" anahtarı. Açıkken yüzeyler buzlu cam; kapalıyken
    // mat, yoksa arkadaki yazılar keskin biçimde içinden görünür.
    property bool blur: true

    FileView {
        path: Quickshell.env("HOME") + "/.config/hypr/look.lua"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: theme.blur = !/^\s*blur = false,/m.test(text())
        onLoadFailed: theme.blur = true
    }

    // Buzlu cam yüzeyler (arkasını rules.lua'daki blur kuralları bulanıklaştırır).
    readonly property color glass: Qt.alpha(surface_container, blur ? 0.66 : 1)
    readonly property color window: Qt.alpha(surface, blur ? 0.68 : 1)
    readonly property color glassHigh: Qt.alpha(surface_container_highest, 0.62)
    readonly property color glassEdge: Qt.alpha(on_surface, 0.10)

    FileView {
        path: Quickshell.env("HOME") + "/.local/state/fanusshell/colors.json"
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
            property string secondary_container: "#4a4458"
            property string on_secondary_container: "#e8def8"
            property string surface_container_highest: "#36343b"
            property string outline: "#938f99"
            property string error: "#f2b8b5"
            property string scrim: "#000000"
        }
    }
}
