import QtQuick
import Quickshell
import qs.theme
import qs.services

Item {
    readonly property real radius: width / 2
    readonly property color tone: Theme.secondary_container

    implicitWidth: 148
    implicitHeight: 148

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Column {
        anchors.centerIn: parent

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: clock.date.toLocaleDateString(I18n.locale, "dddd")
            font.pixelSize: 13
            color: Theme.on_secondary_container
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: clock.date.getDate()
            font.pixelSize: 62
            font.weight: Font.Bold
            color: Theme.on_secondary_container
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: clock.date.toLocaleDateString(I18n.locale, "MMMM")
            font.pixelSize: 13
            color: Theme.on_secondary_container
        }
    }
}
