pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import "../../theme"

ColumnLayout {
    id: root

    property string title
    property string body
    property url imageSource
    property bool openAvailable: true
    signal closeRequested()
    signal openRequested()

    spacing: NotificationGeometry.gap

    RowLayout {
        Layout.fillWidth: true
        Layout.preferredHeight: NotificationGeometry.contentHeight
        Layout.minimumHeight: NotificationGeometry.contentHeight
        spacing: NotificationGeometry.gap

        Image {
            Layout.preferredWidth: NotificationGeometry.imageSize
            Layout.preferredHeight: NotificationGeometry.imageSize
            source: root.imageSource
            fillMode: Image.PreserveAspectCrop
            layer.enabled: GraphicsInfo.api !== GraphicsInfo.Software
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: imageMask
            }

            Rectangle {
                id: imageMask
                anchors.fill: parent
                radius: NotificationGeometry.imageRadius
                visible: false
                layer.enabled: parent.layer.enabled
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: NotificationGeometry.textGap

            Text {
                Layout.fillWidth: true
                text: root.title
                textFormat: Text.PlainText
                font: Typography.notificationTitle
                color: Colors.textPrimary
                elide: Text.ElideRight
                wrapMode: Text.NoWrap
            }

            Text {
                Layout.fillWidth: true
                Layout.preferredHeight: NotificationGeometry.bodyHeight
                text: root.body
                textFormat: Text.PlainText
                font: Typography.notificationBody
                color: Colors.textPrimary
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.preferredHeight: NotificationGeometry.buttonHeight
        spacing: NotificationGeometry.gap

        NotificationButton {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            text: "Close"
            onClicked: root.closeRequested()
        }

        NotificationButton {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            visible: root.openAvailable
            text: "Open App"
            accent: true
            onClicked: root.openRequested()
        }
    }
}
