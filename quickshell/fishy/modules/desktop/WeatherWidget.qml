// Veri Widgets.qml'de wttr.in'den alınır; şehir Ayarlar > Widget'lar'da yazılır.
import QtQuick
import qs.theme
import qs.services

Item {
    id: root

    readonly property real radius: 56
    readonly property color tone: Theme.primary_container
    readonly property var report: Widgets.weather

    function symbol(code) {
        if (code === 113) return "sunny";
        if (code === 116) return "partly_cloudy_day";
        if (code === 119 || code === 122) return "cloud";
        if ([143, 248, 260].includes(code)) return "foggy";
        if ([200, 386, 389, 392, 395].includes(code)) return "thunderstorm";
        if ([179, 227, 230, 323, 326, 329, 332, 335, 338, 368, 371].includes(code)) return "weather_snowy";
        return "rainy";
    }

    implicitWidth: 232
    implicitHeight: 112

    Glyph {
        id: sky
        x: 20
        anchors.verticalCenter: parent.verticalCenter
        text: root.report ? root.symbol(root.report.code) : "location_on"
        size: 56
        color: Theme.on_primary_container

        SequentialAnimation on anchors.verticalCenterOffset {
            loops: Animation.Infinite
            running: sky.visible
            NumberAnimation { to: -4; duration: 1800; easing.type: Easing.InOutSine }
            NumberAnimation { to: 4; duration: 1800; easing.type: Easing.InOutSine }
        }
    }

    Column {
        anchors { left: sky.right; leftMargin: 14; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }

        Text {
            visible: Widgets.weather !== null
            text: (Widgets.weather?.temp ?? "") + "°"
            font.pixelSize: 40
            font.weight: Font.Medium
            color: Theme.on_primary_container
        }

        Text {
            width: parent.width
            elide: Text.ElideRight
            textFormat: Text.PlainText
            visible: Widgets.weather !== null
            text: Widgets.weather ? Widgets.city + ", " + Widgets.weather.text : ""
            font.pixelSize: 12
            color: Theme.on_primary_container
        }

        Text {
            visible: Widgets.weather !== null
            text: Widgets.weather ? "En çok " + Widgets.weather.max + "°, en az " + Widgets.weather.min + "°" : ""
            font.pixelSize: 11
            color: Theme.on_primary_container
        }

        Text {
            width: parent.width
            wrapMode: Text.WordWrap
            visible: Widgets.weather === null
            text: Widgets.city === "" ? "Şehrini Ayarlar > Widget'lar'dan yaz"
                : Widgets.weatherError ? "Hava bilgisi alınamadı" : "Alınıyor…"
            font.pixelSize: 13
            color: Theme.on_primary_container
        }
    }
}
