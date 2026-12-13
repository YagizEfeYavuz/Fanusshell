import QtQuick
import qs.theme
import qs.services

Item {
    id: root

    readonly property real radius: 40

    implicitWidth: 196
    implicitHeight: 248

    function two(n) { return String(n).padStart(2, "0"); }

    Ring {
        id: ring
        anchors { top: parent.top; topMargin: 16; horizontalCenter: parent.horizontalCenter }
        width: 128
        height: 128
        stroke: 10
        value: Widgets.timerLeft / Widgets.timerTotal

        Text {
            anchors.centerIn: parent
            text: root.two(Math.floor(Widgets.timerLeft / 60)) + ":" + root.two(Widgets.timerLeft % 60)
            font.pixelSize: 28
            font.weight: Font.Medium
            color: Theme.on_surface
        }
    }

    Row {
        id: presets
        anchors { top: ring.bottom; topMargin: 10; horizontalCenter: parent.horizontalCenter }
        spacing: 6

        Repeater {
            model: [5, 15, 25]

            Rectangle {
                id: preset
                required property int modelData
                readonly property bool current: Widgets.timerTotal === modelData * 60
                width: 46
                height: 26
                radius: current ? 9 : 13
                color: current ? Theme.secondary_container : Theme.glassHigh
                Behavior on radius { NumberAnimation { duration: 200; easing.type: Easing.OutBack } }

                Text {
                    anchors.centerIn: parent
                    text: preset.modelData + " dk"
                    font.pixelSize: 11
                    color: preset.current ? Theme.on_secondary_container : Theme.on_surface
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Widgets.timerSet(preset.modelData)
                }
            }
        }
    }

    Row {
        anchors { top: presets.bottom; topMargin: 10; horizontalCenter: parent.horizontalCenter }
        spacing: 10

        RoundButton {
            size: 40
            icon: Widgets.timerRunning ? "pause" : "play_arrow"
            active: Widgets.timerRunning
            onClicked: Widgets.timerToggle()
        }
        RoundButton {
            size: 40
            icon: "replay"
            onClicked: Widgets.timerSet(Widgets.timerTotal / 60)
        }
    }
}
