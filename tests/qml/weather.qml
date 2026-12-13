import QtQuick
import Quickshell
import qs.services
import "Check.js" as T

ShellRoot {
    Component.onCompleted: {
        Widgets.weatherRetryMs = 300;
        Widgets.fetchWeather();
    }
    Timer {
        interval: 2500; running: true
        onTriggered: {
            T.check(Widgets.weather !== null && Widgets.weather.temp === "7", "yeniden denemede hava geldi");
            T.check(!Widgets.weatherError, "hata temizlendi");
            console.log("TEST-DONE");
            Qt.quit();
        }
    }
}
