pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../components"
import "../components/notification"
import "../services" as Services
import "../theme"

Preset {
    id: root
    readonly property var notification: Services.IslandController.activeNotification
    readonly property var openAction: notification?.actions.find(action => action.identifier === "default")
    readonly property var appWorkspace: workspaceForNotification()
    readonly property string notificationTitle: notification
        ? notification.summary || notification.appName : "Island Test"
    readonly property string notificationBody: notification ? notification.body
        : "Expandable notification. Tap the island to view this notification body."
    readonly property url notificationImage: {
        if (!notification)
            return Qt.resolvedUrl("../../../assets/notification-preview.png");
        if (notification.image)
            return notification.image;
        const desktopId = notification.desktopEntry.replace(/\.desktop$/i, "");
        const desktopIcon = desktopId ? DesktopEntries.byId(desktopId)?.icon : "";
        return root.resolveNotificationIcon(notification.appIcon)
            || root.resolveNotificationIcon(desktopIcon)
            || Qt.resolvedUrl("../../../assets/icons/bell 1.svg");
    }

    function resolveNotificationIcon(icon: var): var {
        if (!icon)
            return "";
        if (icon.startsWith("/") || icon.startsWith("file:"))
            return icon;
        return Quickshell.iconPath(icon, true);
    }

    dismissOnOutsideClick: effectiveState === "expanded"
    outsideClickState: "normal"

    function workspaceForNotification(): var {
        if (!notification)
            return null;

        const desktopId = notification.desktopEntry.trim().replace(/\.desktop$/i, "").toLowerCase();
        const appName = notification.appName.trim().toLowerCase();
        const windows = Hyprland.toplevels.values.filter(window => window.workspace);
        const matches = id => id ? windows.filter(window => [
            window.wayland?.appId,
            window.lastIpcObject?.class,
            window.lastIpcObject?.initialClass
        ].some(value => value?.toLowerCase() === id)) : [];
        const desktopMatches = matches(desktopId);
        const candidates = desktopMatches.length ? desktopMatches : matches(appName);
        const firstWorkspace = candidates[0]?.workspace;

        // If the app has windows on several workspaces, prefer the one
        // already focused. Otherwise let the notification action choose.
        return candidates.find(window => window.activated)?.workspace
            ?? (candidates.every(window => window.workspace === firstWorkspace) ? firstWorkspace : null)
            ?? null;
    }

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
                openAvailable: !root.notification || !!root.openAction || !!root.appWorkspace
                onCloseRequested: {
                    if (root.notification)
                        root.notification.dismiss();
                    else
                        root.stateRequested("normal");
                }
                onOpenRequested: {
                    const workspace = root.appWorkspace;
                    const action = root.openAction;
                    root.stateRequested("normal");
                    if (workspace && !workspace.focused)
                        workspace.activate();
                    action?.invoke();
                }
            }
        }
    }

    TapHandler {
        enabled: root.expandedEnabled && root.effectiveState !== "expanded"
        onTapped: root.stateRequested("expanded")
    }

}
