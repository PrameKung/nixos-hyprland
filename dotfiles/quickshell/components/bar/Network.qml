import QtQuick
import Quickshell.Networking
import "../network" as NetworkComponents

Rectangle {
    id: root

    function findActiveWifi() {
        const devices = Networking.devices.values;

        for (let deviceIndex = 0; deviceIndex < devices.length; deviceIndex++) {
            const device = devices[deviceIndex];

            if (device.type !== DeviceType.Wifi)
                continue;

            const networks = device.networks.values;

            for (let networkIndex = 0; networkIndex < networks.length; networkIndex++) {
                if (networks[networkIndex].connected)
                    return networks[networkIndex];
            }
        }

        return null;
    }

    function findActiveWired() {
        const devices = Networking.devices.values;

        for (let index = 0; index < devices.length; index++) {
            if (devices[index].type === DeviceType.Wired && devices[index].connected)
                return devices[index];
        }

        return null;
    }

    readonly property var activeWifi: findActiveWifi()
    readonly property var activeWired: findActiveWired()
    readonly property bool connected: activeWifi !== null || activeWired !== null
    readonly property string connectionName: activeWifi !== null ? activeWifi.name
                                               : activeWired !== null ? "Ethernet"
                                               : Networking.wifiEnabled ? "Offline"
                                               : "Wi-Fi off"
    readonly property color statusColor: !connected ? "#f38ba8"
                                         : Networking.connectivity === NetworkConnectivity.Full ? "#8ab4f8"
                                         : Networking.connectivity === NetworkConnectivity.Portal ? "#f9e2af"
                                         : Networking.connectivity === NetworkConnectivity.Limited ? "#f9e2af"
                                         : "#a6adc8"

    implicitWidth: networkRow.implicitWidth + 12
    implicitHeight: 28
    radius: 8
    color: networkMouse.containsMouse || networkMenu.visible ? "#303640" : "#20242b"

    Row {
        id: networkRow

        anchors.centerIn: parent
        spacing: 6

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 7
            height: 7
            radius: 4
            color: root.statusColor
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(contentWidth, 130)
            text: root.connectionName
            elide: Text.ElideRight
            color: "#e6e9ef"
            font.family: "Noto Sans"
            font.pixelSize: 12
            font.weight: Font.DemiBold
        }
    }

    MouseArea {
        id: networkMouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: networkMenu.visible = !networkMenu.visible
    }

    NetworkComponents.NetworkMenu {
        id: networkMenu

        anchorItem: root
    }
}
