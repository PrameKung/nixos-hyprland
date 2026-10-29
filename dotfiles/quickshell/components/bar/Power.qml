pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Rectangle {
    id: root

    implicitWidth: 34
    implicitHeight: 28
    radius: 8
    color: powerMouse.containsMouse ? "#3b2730" : "#20242b"

    Text {
        anchors.centerIn: parent
        text: "⏻"
        color: "#f38ba8"
        font.family: "Noto Sans"
        font.pixelSize: 16
        font.weight: Font.DemiBold
    }

    MouseArea {
        id: powerMouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Quickshell.execDetached(["qs", "ipc", "call", "powerMenu", "toggle"])
    }
}
