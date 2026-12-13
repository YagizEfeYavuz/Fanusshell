// Buzlu cam: arkasındaki duvar kağıdı parçasını bulanıklaştırıp boyar.
// x/y, `backdrop` ile aynı koordinatlarda olmalı.
import QtQuick
import QtQuick.Effects

Item {
    id: glass

    property Item backdrop
    property color tint
    property color edge: Qt.rgba(1, 1, 1, 0.10)
    property real radius: height / 2

    ShaderEffectSource {
        id: grab
        anchors.fill: parent
        sourceItem: glass.backdrop
        sourceRect: Qt.rect(glass.x, glass.y, glass.width, glass.height)
        visible: false
    }

    Rectangle {
        id: shape
        anchors.fill: parent
        radius: glass.radius
        layer.enabled: true
        visible: false
    }

    MultiEffect {
        anchors.fill: parent
        source: grab
        autoPaddingEnabled: false
        blurEnabled: true
        blur: 1.0
        blurMax: 48
        maskEnabled: true
        maskSource: shape
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1.0
    }

    Rectangle {
        anchors.fill: parent
        radius: glass.radius
        color: glass.tint
        border.width: 1
        border.color: glass.edge
    }
}
