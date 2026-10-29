pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root

    readonly property int supportedVersion: 1
    readonly property string settingsDirectory: {
        const configHome = Quickshell.env("XDG_CONFIG_HOME");
        const base = configHome && configHome.length > 0
            ? configHome
            : `${Quickshell.env("HOME")}/.config`;
        return `${base}/minimal-hyprland`;
    }
    readonly property string userPath: `${settingsDirectory}/settings.json`

    property var data: defaultData()
    property string pendingText: ""
    readonly property var dynamicIsland: data.dynamicIsland

    signal saveSucceeded
    signal saveFailed(string message)

    Component.onCompleted: reload()

    function defaultData() {
        return {
            version: 1,
            dynamicIsland: {
                enabled: true,
                defaultPreset: "clock",
                activities: {
                    workspace: { enabled: true, duration: 1000, priority: 10 },
                    volume: { enabled: true, duration: 1000, priority: 20 },
                    brightness: { enabled: true, duration: 1000, priority: 20 },
                    notification: { enabled: true, duration: 5000, priority: 25 },
                    battery: {
                        enabled: true,
                        duration: 2500,
                        priority: 30,
                        showCompact: true
                    }
                },
                appearance: { topMargin: 8, compactGap: 6 },
                animation: { spring: 4, damping: 0.4, mass: 0.8, epsilon: 0.25 }
            }
        };
    }

    function boolValue(value, fallback) {
        return typeof value === "boolean" ? value : fallback;
    }

    function numberValue(value, fallback, minimum, maximum, integer) {
        if (!Number.isFinite(value))
            return fallback;

        const bounded = Math.max(minimum, Math.min(maximum, value));
        return integer ? Math.trunc(bounded) : bounded;
    }

    function normalizeActivity(source, fallback) {
        const value = source && typeof source === "object" ? source : ({});
        return {
            enabled: boolValue(value.enabled, fallback.enabled),
            duration: numberValue(value.duration, fallback.duration, 100, 30000, true),
            priority: numberValue(value.priority, fallback.priority, -100, 100, true)
        };
    }

    function normalize(source) {
        const defaults = defaultData();
        if (!source || typeof source !== "object"
                || source.version !== supportedVersion)
            return defaults;

        const island = source.dynamicIsland && typeof source.dynamicIsland === "object"
            ? source.dynamicIsland
            : ({});
        const activities = island.activities && typeof island.activities === "object"
            ? island.activities
            : ({});
        const appearance = island.appearance && typeof island.appearance === "object"
            ? island.appearance
            : ({});
        const animation = island.animation && typeof island.animation === "object"
            ? island.animation
            : ({});
        const fallback = defaults.dynamicIsland;
        const battery = normalizeActivity(activities.battery,
            fallback.activities.battery);
        battery.showCompact = boolValue(activities.battery?.showCompact,
            fallback.activities.battery.showCompact);

        return {
            version: supportedVersion,
            dynamicIsland: {
                enabled: boolValue(island.enabled, fallback.enabled),
                defaultPreset: island.defaultPreset === "clock"
                    ? island.defaultPreset
                    : fallback.defaultPreset,
                activities: {
                    workspace: normalizeActivity(activities.workspace,
                        fallback.activities.workspace),
                    volume: normalizeActivity(activities.volume,
                        fallback.activities.volume),
                    brightness: normalizeActivity(activities.brightness,
                        fallback.activities.brightness),
                    notification: normalizeActivity(activities.notification,
                        fallback.activities.notification),
                    battery
                },
                appearance: {
                    topMargin: numberValue(appearance.topMargin,
                        fallback.appearance.topMargin, 0, 64, false),
                    compactGap: numberValue(appearance.compactGap,
                        fallback.appearance.compactGap, 0, 64, false)
                },
                animation: {
                    spring: numberValue(animation.spring,
                        fallback.animation.spring, 0.01, 20, false),
                    damping: numberValue(animation.damping,
                        fallback.animation.damping, 0, 1, false),
                    mass: numberValue(animation.mass,
                        fallback.animation.mass, 0.01, 10, false),
                    epsilon: numberValue(animation.epsilon,
                        fallback.animation.epsilon, 0.01, 2, false)
                }
            }
        };
    }

    function reload() {
        try {
            const text = fileView.text();
            data = text.length > 0
                ? normalize(JSON.parse(text))
                : defaultData();
        } catch (error) {
            console.warn(`Settings: invalid JSON at ${userPath}; using defaults`);
            data = defaultData();
        }
    }

    function save(source) {
        const normalized = normalize(source);
        pendingText = `${JSON.stringify(normalized, null, 2)}\n`;
        directoryProcess.exec(["mkdir", "-p", settingsDirectory]);
    }

    function reset() {
        save(defaultData());
    }

    property Process directoryProcess: Process {
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                root.saveFailed(`Unable to create ${root.settingsDirectory}`);
                return;
            }

            fileView.setText(root.pendingText);
        }
    }

    property FileView file: FileView {
        id: fileView

        path: root.userPath
        blockLoading: true
        printErrors: false
        watchChanges: true
        onLoaded: root.reload()
        onFileChanged: reload()
        onLoadFailed: root.data = root.defaultData()
        onSaved: {
            root.reload();
            root.saveSucceeded();
        }
        onSaveFailed: error => root.saveFailed(`Unable to save ${root.userPath}`)
    }
}
