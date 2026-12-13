import QtQuick
import Quickshell.Networking
import qs.theme
import qs.services

Page {
    id: page
    title: I18n.t("Ağ", "Network")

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

    // Kayıtlı parola eskimiş olabilir: hata olunca yenisi sorulur.
    function failed(net) {
        error = net.name + I18n.t(": bağlanılamadı (parola yanlış olabilir)", ": could not connect (wrong password?)");
        if (net.security !== WifiSecurityType.Open)
            asking = net.name;
    }

    function forget(net) {
        net.forget();
        asking = "";
        error = "";
    }

    Card {
        SettingRow {
            icon: "wifi"
            title: "Wi-Fi"
            subtitle: Networking.wifiEnabled ? I18n.t("Açık", "On") : I18n.t("Kapalı", "Off")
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
                    function onConnectionFailed() { page.failed(item.modelData); }
                }

                SettingRow {
                    icon: page.bars(item.modelData.signalStrength)
                    title: item.modelData.name
                    subtitle: item.modelData.connected ? I18n.t("Bağlı — kesmek için tıkla", "Connected — click to disconnect")
                        : item.modelData.stateChanging ? I18n.t("Bağlanıyor…", "Connecting…")
                        : item.modelData.known ? I18n.t("Kayıtlı", "Saved")
                        : item.modelData.security === WifiSecurityType.Open ? I18n.t("Açık ağ", "Open network") : I18n.t("Parola gerekli", "Password required")
                    active: item.modelData.connected
                    onClicked: page.pick(item.modelData)

                    Chip {
                        visible: item.modelData.known
                        text: I18n.t("Unut", "Forget")
                        onClicked: page.forget(item.modelData)
                    }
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
                        text: I18n.t("Parola", "Password")
                        color: Theme.on_surface_variant
                        font.pixelSize: 14
                    }

                    Chip {
                        id: connectChip
                        anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
                        text: I18n.t("Bağlan", "Connect")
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
