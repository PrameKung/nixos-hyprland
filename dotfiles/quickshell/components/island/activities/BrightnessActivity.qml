import QtQuick
import Quickshell

Scope {
    id: root

    required property var screen
    required property var brightnessSource

    property bool activityEnabled: true
    property int eventDuration: 1000
    property int eventPriority: 20

    signal triggered(var eventData)

    Connections {
        target: root.brightnessSource

        function onChanged(percentage): void {
            if (!root.activityEnabled)
                return;

            const screenName = root.screen?.name ?? "unknown";
            root.triggered({
                preset: "brightness",
                duration: root.eventDuration,
                priority: root.eventPriority,
                dedupeKey: `brightness:${screenName}`,
                payload: {
                    percentage
                }
            });
        }
    }
}
