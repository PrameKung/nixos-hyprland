pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Services.SystemTray

Row {
    id: root

    spacing: 4
    visible: SystemTray.items.values.length > 0

    Repeater {
        model: SystemTray.items

        delegate: Rectangle {
            required property var modelData

            width: 28
            height: 28
            radius: 8
            color: trayMouse.containsMouse ? "#303640" : "#20242b"

            Image {
                anchors.centerIn: parent
                width: 18
                height: 18
                source: parent.modelData.icon
                sourceSize.width: 18
                sourceSize.height: 18
                smooth: true
                fillMode: Image.PreserveAspectFit
                visible: source.length > 0
            }

            Text {
                anchors.centerIn: parent
                text: "•"
                color: "#a6adc8"
                font.pixelSize: 18
                visible: parent.modelData.icon.length === 0
            }

            MouseArea {
                id: trayMouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: mouse => {
                    if (mouse.button === Qt.LeftButton)
                        parent.modelData.activate();
                    else if (mouse.button === Qt.RightButton && parent.modelData.hasMenu)
                        parent.modelData.display(root.QSWindow.window, root.x, root.y + root.height);
                }
                onWheel: wheel => parent.modelData.scroll(wheel.angleDelta.y, wheel.angleDelta.x !== 0)
            }

            ToolTip.visible: trayMouse.containsMouse
            ToolTip.text: parent.modelData.tooltipTitle || parent.modelData.title
        }
    }
}
