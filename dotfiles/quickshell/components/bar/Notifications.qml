pragma ComponentBehavior: Bound

import QtQuick

Rectangle {
    id: root

    required property var controller

    implicitWidth: controller.notificationCount > 0 ? 42 : 34
    implicitHeight: 28
    radius: 8
    color: notificationMouse.containsMouse || controller.centerOpen ? "#303640" : "#20242b"

    Text {
        anchors.centerIn: parent
        text: root.controller.notificationCount > 0
            ? "●  " + Math.min(root.controller.notificationCount, 99)
            : "●"
        color: root.controller.notificationCount > 0 ? "#89b4fa" : "#8b919b"
        font.family: "Noto Sans"
        font.pixelSize: 10
        font.weight: Font.DemiBold
    }

    MouseArea {
        id: notificationMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.controller.toggleCenter(root)
    }
}
