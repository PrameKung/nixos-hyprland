pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

PopupWindow {
    id: root

    required property var notificationModel
    property var anchorItem: null
    readonly property bool opened: visible

    signal dismissRequested(var notification)
    signal actionRequested(var notification, var action)
    signal clearRequested()

    readonly property var history: notificationModel.values
        .filter(notification => !notification.transient).slice().reverse()

    function toggle(item): void {
        if (item !== null && item !== undefined)
            root.anchorItem = item;
        if (root.anchorItem !== null)
            root.visible = !root.visible;
    }

    function open(item): void {
        if (item !== null && item !== undefined)
            root.anchorItem = item;
        if (root.anchorItem !== null)
            root.visible = true;
    }

    function close(): void {
        root.visible = false;
    }

    visible: false
    implicitWidth: 420
    implicitHeight: 620
    color: "transparent"
    grabFocus: true

    anchor.item: anchorItem
    anchor.edges: Edges.Bottom | Edges.Right
    anchor.gravity: Edges.Bottom | Edges.Right
    anchor.adjustment: PopupAdjustment.Slide
    anchor.margins.top: 6

    IpcHandler {
        target: "notifications"

        function toggle(): void { root.toggle(null); }
        function open(): void { root.open(null); }
        function close(): void { root.close(); }
    }

    Rectangle {
        id: panel

        anchors.fill: parent
        radius: 12
        color: "#15181d"
        border.width: 1
        border.color: "#303640"
        focus: true

        Keys.onEscapePressed: root.close()

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 10

            RowLayout {
                Layout.fillWidth: true

                Text {
                    Layout.fillWidth: true
                    text: "Notifications"
                    color: "#e6e9ef"
                    font.family: "Noto Sans"
                    font.pixelSize: 17
                    font.weight: Font.DemiBold
                }

                Rectangle {
                    visible: root.history.length > 0
                    implicitWidth: clearText.implicitWidth + 16
                    implicitHeight: 28
                    radius: 8
                    color: clearMouse.containsMouse ? "#3b2730" : "#20242b"

                    Text {
                        id: clearText
                        anchors.centerIn: parent
                        text: "Clear all"
                        color: "#f38ba8"
                        font.family: "Noto Sans"
                        font.pixelSize: 10
                        font.weight: Font.Medium
                    }

                    MouseArea {
                        id: clearMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.clearRequested()
                    }
                }

                Rectangle {
                    width: 28
                    height: 28
                    radius: 8
                    color: closeMouse.containsMouse ? "#303640" : "#20242b"

                    Text {
                        anchors.centerIn: parent
                        text: "×"
                        color: "#a6adc8"
                        font.pixelSize: 17
                    }

                    MouseArea {
                        id: closeMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.close()
                    }
                }
            }

            Text {
                visible: root.history.length === 0
                text: "No notifications"
                color: "#8b919b"
                font.family: "Noto Sans"
                font.pixelSize: 12
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 36
            }

            ListView {
                id: notificationList

                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: root.history.length > 0
                model: root.history
                clip: true
                spacing: 8

                delegate: NotificationCard {
                    id: historyCard

                    required property var modelData

                    width: notificationList.width
                    notification: modelData
                    centerMode: true
                    onDismissRequested: root.dismissRequested(modelData)
                    onActionRequested: action => root.actionRequested(modelData, action)
                }
            }
        }
    }

    onVisibleChanged: {
        if (visible)
            panel.forceActiveFocus();
    }
}
