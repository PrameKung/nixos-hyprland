import QtQuick
import "../../settings" as AppSettings

QtObject {
    property bool enabled: true
    property bool workspaceEnabled: true
    property bool volumeEnabled: true
    property bool brightnessEnabled: true
    property bool notificationEnabled: true
    property bool batteryEnabled: true
    property bool compactBattery: true
    property real workspaceDuration: 1000
    property real volumeDuration: 1000
    property real brightnessDuration: 1000
    property real notificationDuration: 5000
    property real batteryDuration: 2500
    property real topMargin: 8
    property real compactGap: 6
    property real spring: 4
    property real damping: 0.4
    property real mass: 0.8
    property real epsilon: 0.25

    function load(source): void {
        const island = source.dynamicIsland;
        enabled = island.enabled;
        workspaceEnabled = island.activities.workspace.enabled;
        volumeEnabled = island.activities.volume.enabled;
        brightnessEnabled = island.activities.brightness.enabled;
        notificationEnabled = island.activities.notification.enabled;
        batteryEnabled = island.activities.battery.enabled;
        compactBattery = island.activities.battery.showCompact;
        workspaceDuration = island.activities.workspace.duration;
        volumeDuration = island.activities.volume.duration;
        brightnessDuration = island.activities.brightness.duration;
        notificationDuration = island.activities.notification.duration;
        batteryDuration = island.activities.battery.duration;
        topMargin = island.appearance.topMargin;
        compactGap = island.appearance.compactGap;
        spring = island.animation.spring;
        damping = island.animation.damping;
        mass = island.animation.mass;
        epsilon = island.animation.epsilon;
    }

    function toData(): var {
        const current = AppSettings.Settings.dynamicIsland;
        return {
            version: 1,
            dynamicIsland: {
                enabled,
                defaultPreset: "clock",
                activities: {
                    workspace: { enabled: workspaceEnabled, duration: workspaceDuration, priority: current.activities.workspace.priority },
                    volume: { enabled: volumeEnabled, duration: volumeDuration, priority: current.activities.volume.priority },
                    brightness: { enabled: brightnessEnabled, duration: brightnessDuration, priority: current.activities.brightness.priority },
                    notification: { enabled: notificationEnabled, duration: notificationDuration, priority: current.activities.notification.priority },
                    battery: { enabled: batteryEnabled, duration: batteryDuration, priority: current.activities.battery.priority, showCompact: compactBattery }
                },
                appearance: { topMargin, compactGap },
                animation: { spring, damping, mass, epsilon }
            }
        };
    }
}
