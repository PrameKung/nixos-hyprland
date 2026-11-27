pragma ComponentBehavior: Bound

import QtQuick
import "../components"
import "../components/notification"
import "../theme"

Preset {
    id: root
    readonly property string notificationTitle: "Island Test"
    readonly property string notificationBody: "Expandable notification. Tap the island to view this notification body."
    readonly property url notificationImage: Qt.resolvedUrl("../../../assets/notification-preview.png")

    dismissOnOutsideClick: effectiveState === "expanded"
    outsideClickState: "normal"

    leftIcon: Component {
        Image {
            source: root.notificationImage
            fillMode: Image.PreserveAspectCrop
        }
    }

    normalSize: Qt.size(220, Geometry.pillCompactHeight)
    expandedSize: Qt.size(360, 122)

    normalContent: Component {
        Text {
            leftPadding: NotificationGeometry.previewTextInset
            text: root.notificationBody
            font: Typography.notificationTitle
            color: Colors.textPrimary
            horizontalAlignment: Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
            textFormat: Text.PlainText
            wrapMode: Text.NoWrap
            elide: Text.ElideRight
        }
    }

    expandedContent: Component {
        Item {
            NotificationContent {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                // Lay out at the final size while the host reveals the content.
                width: root.expandedSize.width - 2 * Geometry.pillExpandedContentInset
                height: root.expandedSize.height - 2 * Geometry.pillExpandedContentInset
                title: root.notificationTitle
                body: root.notificationBody
                imageSource: root.notificationImage
                onCloseRequested: root.stateRequested("normal")
                onOpenRequested: root.stateRequested("normal")
            }
        }
    }

    TapHandler {
        enabled: root.expandedEnabled && root.effectiveState !== "expanded"
        onTapped: root.stateRequested("expanded")
    }

}
