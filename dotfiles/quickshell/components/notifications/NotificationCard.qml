pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell

Rectangle {
    id: root

    required property var notification
    property bool centerMode: false

    signal dismissRequested()
    signal actionRequested(var action)

    implicitHeight: content.implicitHeight + 24
    radius: 12
    color: centerMode ? "#20242b" : "#15181d"
    border.width: 1
    border.color: "#303640"

    RowLayout {
        id: content

        anchors.fill: parent
        anchors.margins: 12
        spacing: 10

        Image {
            Layout.alignment: Qt.AlignTop
            Layout.preferredWidth: 36
            Layout.preferredHeight: 36
            source: root.notification.image.length > 0
                ? root.notification.image
                : Quickshell.iconPath(root.notification.appIcon, "dialog-information")
            sourceSize.width: 36
            sourceSize.height: 36
            fillMode: Image.PreserveAspectFit
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            Text {
                Layout.fillWidth: true
                text: root.notification.appName.length > 0
                    ? root.notification.appName : "Notification"
                color: "#8b919b"
                font.family: "Noto Sans"
                font.pixelSize: 10
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                text: root.notification.summary
                color: "#e6e9ef"
                font.family: "Noto Sans"
                font.pixelSize: 13
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                visible: text.length > 0
                text: root.notification.body
                color: "#cdd1d8"
                font.family: "Noto Sans"
                font.pixelSize: 11
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                maximumLineCount: root.centerMode ? 5 : 3
                elide: Text.ElideRight
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 3
                spacing: 6
                visible: root.notification.actions.length > 0

                Repeater {
                    model: root.notification.actions

                    delegate: Rectangle {
                        id: actionButton

                        required property var modelData

                        implicitWidth: actionText.implicitWidth + 16
                        implicitHeight: 26
                        radius: 7
                        color: actionMouse.containsMouse ? "#454c59" : "#303640"

                        Text {
                            id: actionText
                            anchors.centerIn: parent
                            text: actionButton.modelData.text
                            color: "#e6e9ef"
                            font.family: "Noto Sans"
                            font.pixelSize: 10
                            font.weight: Font.Medium
                        }

                        MouseArea {
                            id: actionMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.actionRequested(actionButton.modelData)
                        }
                    }
                }

                Item { Layout.fillWidth: true }
            }
        }

        Rectangle {
            Layout.alignment: Qt.AlignTop
            width: 24
            height: 24
            radius: 7
            color: closeMouse.containsMouse ? "#303640" : "transparent"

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
                onClicked: root.dismissRequested()
            }
        }
    }
}
