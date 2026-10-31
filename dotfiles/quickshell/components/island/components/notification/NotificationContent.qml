pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../../theme"

ColumnLayout {
    id: root

    property string title
    property string body
    property url imageSource
    signal closeRequested()
    signal openRequested()

    spacing: Geometry.notificationGap

    RowLayout {
        Layout.fillWidth: true
        Layout.preferredHeight: Geometry.notificationContentHeight
        Layout.minimumHeight: Geometry.notificationContentHeight
        spacing: Geometry.notificationGap

        Image {
            Layout.preferredWidth: Geometry.notificationImageSize
            Layout.preferredHeight: Geometry.notificationImageSize
            source: root.imageSource
            fillMode: Image.PreserveAspectFit
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Geometry.notificationTextGap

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
                Layout.preferredHeight: Geometry.notificationBodyHeight
                text: root.body
                textFormat: Text.PlainText
                font: Typography.notificationBody
                color: Colors.textPrimary
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.preferredHeight: Geometry.notificationButtonHeight
        spacing: Geometry.notificationGap

        NotificationButton {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            text: "Close"
            onClicked: root.closeRequested()
        }

        NotificationButton {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            text: "Open App"
            accent: true
            onClicked: root.openRequested()
        }
    }
}
