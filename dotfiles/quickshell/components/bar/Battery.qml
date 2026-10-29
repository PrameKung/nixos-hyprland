import QtQuick
import Quickshell.Services.UPower

Rectangle {
    id: root

    readonly property var battery: UPower.displayDevice
    readonly property bool available: battery?.ready
                                           && battery?.isPresent
                                           && battery?.isLaptopBattery
    readonly property real charge: available
                                         ? Math.max(0, Math.min(1, battery.percentage))
                                         : 0
    readonly property int percentage: Math.round(charge * 100)
    readonly property bool charging: battery?.state === UPowerDeviceState.Charging
                                          || battery?.state === UPowerDeviceState.PendingCharge
    readonly property color statusColor: percentage <= 15 ? "#f38ba8"
                                         : charging ? "#a6e3a1"
                                         : "#8ab4f8"

    visible: available
    implicitWidth: batteryRow.implicitWidth + 12
    implicitHeight: 28
    radius: 8
    color: "#20242b"

    Row {
        id: batteryRow

        anchors.centerIn: parent
        spacing: 6

        Item {
            width: 23
            height: 14

            Rectangle {
                id: batteryBody

                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: 20
                height: 12
                radius: 3
                color: "transparent"
                border.width: 1
                border.color: root.statusColor

                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: 2
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(2, (parent.width - 4) * root.charge)
                    height: parent.height - 4
                    radius: 1
                    color: root.statusColor
                }
            }

            Rectangle {
                anchors.left: batteryBody.right
                anchors.leftMargin: 1
                anchors.verticalCenter: parent.verticalCenter
                width: 2
                height: 6
                radius: 1
                color: root.statusColor
            }

            Text {
                anchors.centerIn: batteryBody
                visible: root.charging
                text: "+"
                color: "#0b0d10"
                font.family: "Noto Sans"
                font.pixelSize: 9
                font.weight: Font.Bold
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.percentage + "%"
            color: "#e6e9ef"
            font.family: "Noto Sans"
            font.pixelSize: 12
            font.weight: Font.DemiBold
        }
    }
}
