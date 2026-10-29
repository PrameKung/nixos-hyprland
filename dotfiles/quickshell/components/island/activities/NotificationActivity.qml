import QtQuick
import Quickshell

Scope {
    id: root

    required property var screen
    required property var notificationSource

    property bool activityEnabled: true
    property int eventDuration: 5000
    property int eventPriority: 25

    signal triggered(var eventData)

    function handleNotification(notification, targetScreen): void {
        if (!activityEnabled || notification === null)
            return;

        if (targetScreen?.name !== screen?.name)
            return;

        const screenName = screen?.name ?? "unknown";
        const appIcon = notification.appIcon?.toString() ?? "";
        const iconSource = appIcon.length > 0
            ? Quickshell.iconPath(appIcon)
            : Qt.resolvedUrl("../../../assets/icons/bell.svg");
        const title = notification.summary?.length > 0
            ? notification.summary
            : notification.appName?.length > 0
            ? notification.appName
            : "Notification";
        const appName = notification.appName?.length > 0
            ? notification.appName
            : "Notification";
        const body = notification.body?.toString() ?? "";

        triggered({
            preset: "notification",
            duration: eventDuration,
            priority: eventPriority,
            dedupeKey: `notification:${screenName}`,
            payload: {
                iconSource,
                appName,
                title,
                body
            }
        });
    }

    Connections {
        target: root.notificationSource

        function onNotificationReceived(notification, targetScreen): void {
            root.handleNotification(notification, targetScreen);
        }
    }
}
