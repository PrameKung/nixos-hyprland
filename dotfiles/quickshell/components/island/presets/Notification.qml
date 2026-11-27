pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../components"
import "../components/notification"
import "../services" as Services
import "../theme"

Preset {
    id: root
    readonly property var notification: Services.IslandController.activeNotification
    readonly property var openAction: notification?.actions.find(action => action.identifier === "default")
    readonly property string notificationTitle: notification
        ? notification.summary || notification.appName : "Island Test"
    readonly property string notificationBody: notification ? notification.body
        : "Expandable notification. Tap the island to view this notification body."
    readonly property url notificationImage: {
        if (!notification)
            return Qt.resolvedUrl("../../../assets/notification-preview.png");
        if (notification.image)
            return notification.image;
        const icon = notification.appIcon;
        if (icon.startsWith("/") || icon.startsWith("file:"))
            return icon;
        return (icon && Quickshell.iconPath(icon, true))
            || Qt.resolvedUrl("../../../assets/icons/bell 1.svg");
    }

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
            text: root.notificationBody || root.notificationTitle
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
                openAvailable: !root.notification || !!root.openAction
                onCloseRequested: {
                    if (root.notification)
                        root.notification.dismiss();
                    else
                        root.stateRequested("normal");
                }
                onOpenRequested: {
                    root.stateRequested("normal");
                    root.openAction?.invoke();
                }
            }
        }
    }

    TapHandler {
        enabled: root.expandedEnabled && root.effectiveState !== "expanded"
        onTapped: root.stateRequested("expanded")
    }

}
