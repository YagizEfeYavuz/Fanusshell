import QtQuick
import Quickshell.Networking
import qs.theme

Page {
    id: page
    title: "Ağ"

    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var networks: (wifi?.networks.values ?? []).slice()
        .sort((a, b) => (b.connected - a.connected) || (b.signalStrength - a.signalStrength))
    property string asking: "" // parolası sorulan ağ
    property string error: ""

    Component.onCompleted: if (wifi) wifi.scannerEnabled = true
    onWifiChanged: if (wifi) wifi.scannerEnabled = true
    Component.onDestruction: if (wifi) wifi.scannerEnabled = false

    function bars(s) {
        return s > 0.75 ? "signal_wifi_4_bar" : s > 0.5 ? "network_wifi_3_bar"
            : s > 0.25 ? "network_wifi_2_bar" : "network_wifi_1_bar";
    }

    function pick(net) {
        error = "";
        if (net.connected)
            net.disconnect();
        else if (net.known || net.security === WifiSecurityType.Open)
            net.connect();
        else
            asking = net.name;
    }

    Card {
        SettingRow {
            icon: "wifi"
            title: "Wi-Fi"
            subtitle: Networking.wifiEnabled ? "Açık" : "Kapalı"
            MSwitch {
                checked: Networking.wifiEnabled
                onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
            }
        }
    }

    Text {
        visible: page.error !== ""
        text: page.error
        color: Theme.error
        font.pixelSize: 13
    }

    Card {
        visible: Networking.wifiEnabled

        Repeater {
            model: page.networks

            Column {
                id: item
                required property var modelData
                width: parent.width

                Connections {
                    target: item.modelData
                    function onConnectionFailed() {
                        page.error = item.modelData.name + ": bağlanılamadı (parola yanlış olabilir)";
                    }
                }

                SettingRow {
                    icon: page.bars(item.modelData.signalStrength)
                    title: item.modelData.name
                    subtitle: item.modelData.connected ? "Bağlı — kesmek için tıkla"
                        : item.modelData.stateChanging ? "Bağlanıyor…"
                        : item.modelData.known ? "Kayıtlı"
                        : item.modelData.security === WifiSecurityType.Open ? "Açık ağ" : "Parola gerekli"
                    active: item.modelData.connected
                    onClicked: page.pick(item.modelData)
                }

                Rectangle {
                    visible: page.asking === item.modelData.name
                    width: parent.width
                    height: 46
                    radius: 14
                    color: Theme.surface_container_high

                    TextInput {
                        id: password
                        anchors { fill: parent; leftMargin: 16; rightMargin: 110 }
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: TextInput.Password
                        color: Theme.on_surface
                        font.pixelSize: 14
                        clip: true
                        onVisibleChanged: if (visible) forceActiveFocus()
                        onAccepted: connectChip.clicked()
                    }

                    Text {
                        anchors { left: password.left; verticalCenter: parent.verticalCenter }
                        visible: password.text === ""
                        text: "Parola"
                        color: Theme.on_surface_variant
                        font.pixelSize: 14
                    }

                    Chip {
                        id: connectChip
                        anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
                        text: "Bağlan"
                        filled: true
                        onClicked: {
                            item.modelData.connectWithPsk(password.text);
                            password.text = "";
                            page.asking = "";
                        }
                    }
                }
            }
        }
    }
}
