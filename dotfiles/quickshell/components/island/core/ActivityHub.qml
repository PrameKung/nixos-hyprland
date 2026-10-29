pragma ComponentBehavior: Bound

import Quickshell
import "../activities" as IslandActivities
import "../../settings" as AppSettings

Scope {
    id: root

    required property var screen
    required property var notificationSource
    required property var brightnessSource

    signal eventTriggered(var eventData)
    signal eventCancelled(string dedupeKey)

    readonly property string screenName: screen?.name ?? "unknown"

    IslandActivities.WorkspaceActivity {
        screen: root.screen
        activityEnabled: AppSettings.Settings.dynamicIsland.activities.workspace.enabled
        eventDuration: AppSettings.Settings.dynamicIsland.activities.workspace.duration
        eventPriority: AppSettings.Settings.dynamicIsland.activities.workspace.priority
        onTriggered: eventData => root.eventTriggered(eventData)
        onActivityEnabledChanged: {
            if (!activityEnabled)
                root.eventCancelled(`workspace:${root.screenName}`);
        }
    }

    IslandActivities.VolumeActivity {
        screen: root.screen
        activityEnabled: AppSettings.Settings.dynamicIsland.activities.volume.enabled
        eventDuration: AppSettings.Settings.dynamicIsland.activities.volume.duration
        eventPriority: AppSettings.Settings.dynamicIsland.activities.volume.priority
        onTriggered: eventData => root.eventTriggered(eventData)
        onActivityEnabledChanged: {
            if (!activityEnabled)
                root.eventCancelled(`volume:${root.screenName}`);
        }
    }

    IslandActivities.BrightnessActivity {
        screen: root.screen
        brightnessSource: root.brightnessSource
        activityEnabled: AppSettings.Settings.dynamicIsland.activities.brightness.enabled
        eventDuration: AppSettings.Settings.dynamicIsland.activities.brightness.duration
        eventPriority: AppSettings.Settings.dynamicIsland.activities.brightness.priority
        onTriggered: eventData => root.eventTriggered(eventData)
        onActivityEnabledChanged: {
            if (!activityEnabled)
                root.eventCancelled(`brightness:${root.screenName}`);
        }
    }

    IslandActivities.BatteryActivity {
        screen: root.screen
        activityEnabled: AppSettings.Settings.dynamicIsland.activities.battery.enabled
        chargingDuration: AppSettings.Settings.dynamicIsland.activities.battery.duration
        chargingPriority: AppSettings.Settings.dynamicIsland.activities.battery.priority
        showCompact: AppSettings.Settings.dynamicIsland.activities.battery.showCompact
        onTriggered: eventData => root.eventTriggered(eventData)
        onActivityEnabledChanged: {
            if (!activityEnabled)
                root.eventCancelled(`battery:${root.screenName}`);
            else
                emitCompactState();
        }
        onShowCompactChanged: {
            if (!showCompact)
                root.eventCancelled(`battery:${root.screenName}`);
            else
                emitCompactState();
        }
    }

    IslandActivities.NotificationActivity {
        screen: root.screen
        notificationSource: root.notificationSource
        activityEnabled: AppSettings.Settings.dynamicIsland.activities.notification.enabled
        eventDuration: AppSettings.Settings.dynamicIsland.activities.notification.duration
        eventPriority: AppSettings.Settings.dynamicIsland.activities.notification.priority
        onTriggered: eventData => root.eventTriggered(eventData)
        onActivityEnabledChanged: {
            if (!activityEnabled)
                root.eventCancelled(`notification:${root.screenName}`);
        }
    }
}
