import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking

PopupWindow {
    id: root

    required property var anchorItem

    property var selectedNetwork: null
    property string errorMessage: ""

    function supportsPsk(network) {
        return network.security === WifiSecurityType.Sae
            || network.security === WifiSecurityType.Wpa2Psk
            || network.security === WifiSecurityType.WpaPsk;
    }

    function securityLabel(network) {
        if (network.security === WifiSecurityType.Open)
            return "Open";
        if (network.security === WifiSecurityType.Owe)
            return "Enhanced open";
        if (supportsPsk(network))
            return "Secured";

        return "Advanced security";
    }

    function activateNetwork(network) {
        errorMessage = "";

        if (network.connected) {
            network.disconnect();
            return;
        }

        if (network.known
                || network.security === WifiSecurityType.Open
                || network.security === WifiSecurityType.Owe) {
            network.connect();
            return;
        }

        if (supportsPsk(network)) {
            selectedNetwork = network;
            passwordInput.text = "";
            passwordInput.forceActiveFocus();
            return;
        }

        errorMessage = "เครือข่ายนี้ต้องตั้งค่าผ่าน nmcli";
    }

    function submitPassword() {
        if (selectedNetwork === null || passwordInput.text.length === 0) {
            errorMessage = "กรุณาใส่รหัสผ่าน Wi-Fi";
            return;
        }

        selectedNetwork.connectWithPsk(passwordInput.text);
        passwordInput.text = "";
        selectedNetwork = null;
        errorMessage = "";
    }

    visible: false
    implicitWidth: 360
    implicitHeight: 430
    color: "transparent"
    grabFocus: true

    anchor.item: anchorItem
    anchor.edges: Edges.Bottom | Edges.Right
    anchor.gravity: Edges.Bottom | Edges.Right
    anchor.adjustment: PopupAdjustment.Slide
    anchor.margins.top: 6

    onVisibleChanged: {
        if (!visible) {
            selectedNetwork = null;
            passwordInput.text = "";
            errorMessage = "";
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 12
        color: "#15181d"
        border.width: 1
        border.color: "#303640"

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Column {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: "Network"
                        color: "#e6e9ef"
                        font.family: "Noto Sans"
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                    }

                    Text {
                        text: Networking.connectivity === NetworkConnectivity.Full ? "Internet connected"
                            : Networking.connectivity === NetworkConnectivity.Portal ? "Sign-in required"
                            : Networking.connectivity === NetworkConnectivity.Limited ? "Limited connection"
                            : "No internet connection"
                        color: "#a6adc8"
                        font.family: "Noto Sans"
                        font.pixelSize: 11
                    }
                }

                Text {
                    text: "Wi-Fi"
                    color: "#cdd1d8"
                    font.family: "Noto Sans"
                    font.pixelSize: 12
                }

                Rectangle {
                    id: wifiSwitch

                    width: 38
                    height: 22
                    radius: 11
                    color: Networking.wifiEnabled ? "#8ab4f8" : "#303640"
                    opacity: Networking.wifiHardwareEnabled ? 1 : 0.45

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        x: Networking.wifiEnabled ? parent.width - width - 3 : 3
                        width: 16
                        height: 16
                        radius: 8
                        color: Networking.wifiEnabled ? "#0b0d10" : "#a6adc8"

                        Behavior on x {
                            NumberAnimation { duration: 120 }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: Networking.wifiHardwareEnabled
                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#303640"
            }

            Text {
                Layout.fillWidth: true
                visible: root.errorMessage.length > 0
                text: root.errorMessage
                wrapMode: Text.Wrap
                color: "#f38ba8"
                font.family: "Noto Sans"
                font.pixelSize: 11
            }

            Flickable {
                id: networkFlickable

                Layout.fillWidth: true
                Layout.fillHeight: true
                contentWidth: width
                contentHeight: deviceList.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: deviceList

                    width: networkFlickable.width
                    spacing: 8

                    Text {
                        visible: Networking.devices.values.length === 0
                        text: "ไม่พบอุปกรณ์เครือข่าย"
                        color: "#a6adc8"
                        font.family: "Noto Sans"
                        font.pixelSize: 12
                    }

                    Repeater {
                        model: Networking.devices

                        delegate: Column {
                            id: deviceDelegate

                            required property var modelData

                            readonly property bool isWifi: modelData.type === DeviceType.Wifi
                            readonly property bool isWired: modelData.type === DeviceType.Wired

                            width: deviceList.width
                            spacing: 4

                            Binding {
                                target: deviceDelegate.modelData
                                property: "scannerEnabled"
                                value: root.visible
                                when: deviceDelegate.isWifi
                            }

                            Rectangle {
                                visible: deviceDelegate.isWired
                                width: parent.width
                                height: visible ? 42 : 0
                                radius: 8
                                color: "#20242b"

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 10
                                    anchors.rightMargin: 10

                                    Column {
                                        Layout.fillWidth: true

                                        Text {
                                            text: "Ethernet"
                                            color: "#e6e9ef"
                                            font.family: "Noto Sans"
                                            font.pixelSize: 12
                                            font.weight: Font.DemiBold
                                        }

                                        Text {
                                            text: deviceDelegate.modelData.name
                                            color: "#8b919b"
                                            font.family: "Noto Sans"
                                            font.pixelSize: 10
                                        }
                                    }

                                    Text {
                                        text: deviceDelegate.modelData.connected ? "Connected" : "Disconnected"
                                        color: deviceDelegate.modelData.connected ? "#a6e3a1" : "#8b919b"
                                        font.family: "Noto Sans"
                                        font.pixelSize: 11
                                    }
                                }
                            }

                            Text {
                                visible: deviceDelegate.isWifi
                                text: deviceDelegate.modelData.name
                                color: "#8b919b"
                                font.family: "Noto Sans"
                                font.pixelSize: 10
                                font.weight: Font.DemiBold
                            }

                            Repeater {
                                model: deviceDelegate.isWifi ? deviceDelegate.modelData.networks : 0

                                delegate: Rectangle {
                                    id: networkRow

                                    required property var modelData

                                    width: deviceDelegate.width
                                    height: 42
                                    radius: 8
                                    color: networkMouse.containsMouse ? "#303640"
                                         : modelData.connected ? "#252f3d"
                                         : "#20242b"

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 10
                                        anchors.rightMargin: 10
                                        spacing: 8

                                        Rectangle {
                                            width: 7
                                            height: 7
                                            radius: 4
                                            color: networkRow.modelData.connected ? "#8ab4f8" : "#737985"
                                        }

                                        Column {
                                            Layout.fillWidth: true

                                            Text {
                                                width: parent.width
                                                text: networkRow.modelData.name
                                                elide: Text.ElideRight
                                                color: "#e6e9ef"
                                                font.family: "Noto Sans"
                                                font.pixelSize: 12
                                                font.weight: Font.DemiBold
                                            }

                                            Text {
                                                text: networkRow.modelData.stateChanging ? "Connecting..."
                                                    : networkRow.modelData.connected ? "Connected"
                                                    : root.securityLabel(networkRow.modelData)
                                                color: networkRow.modelData.connected ? "#8ab4f8" : "#8b919b"
                                                font.family: "Noto Sans"
                                                font.pixelSize: 10
                                            }
                                        }

                                        Text {
                                            text: Math.round(networkRow.modelData.signalStrength * 100) + "%"
                                            color: "#a6adc8"
                                            font.family: "Noto Sans"
                                            font.pixelSize: 11
                                        }
                                    }

                                    MouseArea {
                                        id: networkMouse

                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        hoverEnabled: true
                                        enabled: !networkRow.modelData.stateChanging
                                        onClicked: root.activateNetwork(networkRow.modelData)
                                    }

                                    Connections {
                                        target: networkRow.modelData

                                        function onConnectionFailed(reason) {
                                            root.errorMessage = "เชื่อมต่อไม่สำเร็จ: "
                                                + ConnectionFailReason.toString(reason);
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                visible: root.selectedNetwork !== null
                implicitHeight: passwordColumn.implicitHeight + 16
                radius: 8
                color: "#20242b"
                border.width: 1
                border.color: "#303640"

                ColumnLayout {
                    id: passwordColumn

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 8

                    Text {
                        Layout.fillWidth: true
                        text: root.selectedNetwork === null ? "" : "รหัสผ่านสำหรับ " + root.selectedNetwork.name
                        elide: Text.ElideRight
                        color: "#e6e9ef"
                        font.family: "Noto Sans"
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Rectangle {
                            Layout.fillWidth: true
                            height: 30
                            radius: 6
                            color: "#15181d"
                            border.width: passwordInput.activeFocus ? 1 : 0
                            border.color: "#8ab4f8"

                            TextInput {
                                id: passwordInput

                                anchors.fill: parent
                                anchors.leftMargin: 8
                                anchors.rightMargin: 8
                                verticalAlignment: TextInput.AlignVCenter
                                echoMode: TextInput.Password
                                color: "#e6e9ef"
                                selectionColor: "#8ab4f8"
                                selectedTextColor: "#0b0d10"
                                font.family: "Noto Sans"
                                font.pixelSize: 12
                                onAccepted: root.submitPassword()
                            }
                        }

                        Rectangle {
                            width: 70
                            height: 30
                            radius: 6
                            color: connectMouse.containsMouse ? "#9bc1fa" : "#8ab4f8"

                            Text {
                                anchors.centerIn: parent
                                text: "Connect"
                                color: "#0b0d10"
                                font.family: "Noto Sans"
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                            }

                            MouseArea {
                                id: connectMouse

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.submitPassword()
                            }
                        }
                    }
                }
            }
        }
    }
}
