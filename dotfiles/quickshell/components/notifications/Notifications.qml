pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Notifications

Scope {
    id: root

    signal notificationReceived(var notification, var targetScreen)

    readonly property int notificationCount: server.trackedNotifications.values
        .filter(notification => !notification.transient).length
    readonly property bool centerOpen: center.opened
    property var popupNotifications: []
    property var popupScreen: Quickshell.screens[0]

    function focusedScreen(): var {
        const monitor = Hyprland.focusedMonitor;
        if (monitor !== null) {
            const screen = Quickshell.screens.find(candidate => candidate.name === monitor.name);
            if (screen !== undefined)
                return screen;
        }
        return Quickshell.screens[0];
    }

    function popupTimeout(notification): int {
        if (notification === null || notification.expireTimeout <= 0)
            return 5000;
        return Math.max(3000, Math.min(10000, notification.expireTimeout * 1000));
    }

    function enqueuePopup(notification): void {
        root.popupScreen = root.focusedScreen();
        root.notificationReceived(notification, root.popupScreen);
        const pending = root.popupNotifications.slice();
        pending.push(notification);
        while (pending.length > 4)
            pending.shift();
        root.popupNotifications = pending;
    }

    function removePopup(notification): void {
        root.popupNotifications = root.popupNotifications
            .filter(item => item !== notification);
    }

    function timeoutPopup(notification): void {
        root.removePopup(notification);
        if (notification !== null && notification.transient)
            notification.expire();
    }

    function dismissNotification(notification): void {
        root.removePopup(notification);
        if (notification !== null)
            notification.dismiss();
    }

    function invokeAction(notification, action): void {
        root.removePopup(notification);
        if (action !== null)
            action.invoke();
    }

    function toggleCenter(anchorItem): void {
        center.toggle(anchorItem);
    }

    function openCenter(anchorItem): void {
        center.open(anchorItem);
    }

    function closeCenter(): void {
        center.close();
    }

    NotificationServer {
        id: server

        bodySupported: true
        bodyMarkupSupported: false
        imageSupported: true
        bodyImagesSupported: true
        actionsSupported: true
        keepOnReload: true
        persistenceSupported: true

        onNotification: notification => {
            notification.tracked = true;

            // Notifications restored during a config reload already appeared
            // once and should only return to the notification center.
            if (!notification.lastGeneration)
                root.enqueuePopup(notification);
        }
    }

    NotificationPopup {
        targetScreen: root.popupScreen
        notifications: root.popupNotifications
        timeoutFor: notification => root.popupTimeout(notification)
        onTimedOut: notification => root.timeoutPopup(notification)
        onDismissRequested: notification => root.dismissNotification(notification)
        onActionRequested: (notification, action) => root.invokeAction(notification, action)
        onNotificationClosed: notification => root.removePopup(notification)
    }

    NotificationCenter {
        id: center

        notificationModel: server.trackedNotifications
        onDismissRequested: notification => root.dismissNotification(notification)
        onActionRequested: (notification, action) => root.invokeAction(notification, action)
        onClearRequested: {
            const notifications = server.trackedNotifications.values.slice();
            for (const notification of notifications) {
                if (!notification.transient)
                    root.dismissNotification(notification);
            }
        }
    }
}
