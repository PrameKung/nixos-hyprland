pragma Singleton

import QtQuick
import Quickshell.Io
import Quickshell.Services.Notifications
import Quickshell.Services.Pipewire
import ".." as Island

QtObject {
    id: root

    readonly property string currentPreset: runtime.preset || Island.Settings.defaultPreset
    readonly property string currentState: runtime.state
    readonly property bool isTransient: dismissal.running
    readonly property Notification activeNotification: runtime.notification
    readonly property PwNode soundSink: Pipewire.defaultAudioSink
    readonly property PwNodeAudio soundAudio: soundSink?.ready ? soundSink.audio : null

    readonly property PwObjectTracker soundTracker: PwObjectTracker {
        objects: root.soundSink ? [root.soundSink] : []
    }

    function showSoundChange(): void {
        if (currentPreset !== "sound" || isTransient)
            showPreset("sound", "normal", Island.Settings.soundDisplayDurationMs);
    }

    readonly property Connections soundEvents: Connections {
        target: root.soundAudio
        function onVolumesChanged() { root.showSoundChange(); }
        function onMutedChanged() { root.showSoundChange(); }
    }

    // Runtime state is separate from persistent user preferences.
    readonly property QtObject runtime: QtObject {
        property string preset: ""
        property string state: "normal"
        property Notification notification: null
    }

    function supportsState(preset: string, state: string): bool {
        if (preset === "clipboard" || preset === "wallpaper")
            return state === "expanded" && Island.Settings.presentationStyle !== "topbar";
        if (!Island.Settings.defaultPresets.includes(preset))
            return false;
        if (state === "normal")
            return true;
        return (preset === "appsearch" || preset === "power" || preset === "notification")
            && state === "expanded" && Island.Settings.presentationStyle !== "topbar";
    }

    // Latest explicit event replaces the previous one. Zero duration persists.
    function showPreset(preset, state = "normal", durationMs = 0): bool {
        if (!supportsState(preset, state) || !Number.isInteger(durationMs)
            || durationMs < 0 || durationMs > 2147483647)
            return false;
        dismissal.stop();
        runtime.state = state;
        runtime.preset = preset;
        if (durationMs > 0) {
            dismissal.interval = durationMs;
            dismissal.start();
        }
        return true;
    }

    // Interaction cancels automatic dismissal while the user handles a preset.
    function setState(state: string): bool {
        if (!supportsState(currentPreset, state))
            return false;
        dismissal.stop();
        runtime.state = state;
        return true;
    }

    function dismiss(): void {
        dismissal.stop();
        runtime.state = "normal";
        runtime.preset = "";
    }

    readonly property NotificationServer notificationServer: NotificationServer {
        actionsSupported: true
        imageSupported: true
        keepOnReload: false

        onNotification: notification => {
            const previous = root.activeNotification;
            notification.tracked = true;
            root.runtime.notification = notification;
            if (previous && previous !== notification)
                previous.expire();
            root.showPreset("notification");
            notificationExpiry.restart();
            if (notification.expireTimeout === 0)
                notificationExpiry.stop();
        }
    }

    readonly property Timer notificationExpiry: Timer {
        id: notificationExpiry
        interval: root.activeNotification?.expireTimeout > 0
            ? Math.min(2147483647, root.activeNotification.expireTimeout)
            : Island.Settings.notificationDisplayDurationMs
        onTriggered: root.activeNotification?.expire()
    }

    readonly property Connections notificationEvents: Connections {
        target: root.activeNotification
        function onClosed() {
            notificationExpiry.stop();
            root.runtime.notification = null;
            if (root.currentPreset === "notification")
                root.dismiss();
        }
    }

    readonly property IpcHandler searchIpc: IpcHandler {
        target: "islandSearch"
        function open(): bool {
            if (!root.supportsState("appsearch", "expanded")) return false;
            ApplicationSearch.query = "";
            return root.showPreset("appsearch", "expanded");
        }
        function close(): void {
            if (root.currentPreset === "appsearch") root.dismiss();
        }
        function toggle(): bool {
            if (root.currentPreset === "appsearch" && root.currentState === "expanded") {
                root.dismiss();
                return true;
            }
            return open();
        }
    }

    readonly property IpcHandler clipboardIpc: IpcHandler {
        target: "islandClipboard"
        function toggle(): bool {
            if (root.currentPreset === "clipboard") {
                root.dismiss();
                return true;
            }
            if (!root.showPreset("clipboard", "expanded"))
                return false;
            ClipboardHistory.refresh();
            return true;
        }
    }

    readonly property IpcHandler wallpaperIpc: IpcHandler {
        target: "islandWallpaper"
        function toggle(): bool {
            if (root.currentPreset === "wallpaper") {
                root.dismiss();
                return true;
            }
            if (!root.showPreset("wallpaper", "expanded"))
                return false;
            WallpaperSource.refresh();
            return true;
        }
    }

    readonly property IpcHandler powerIpc: IpcHandler {
        target: "islandPower"
        function open(): bool { return root.showPreset("power", "expanded"); }
        function close(): void {
            if (root.currentPreset === "power") root.dismiss();
        }
        function toggle(): bool {
            if (root.currentPreset === "power" && root.currentState === "expanded") {
                root.dismiss();
                return true;
            }
            return open();
        }
    }

    readonly property IpcHandler soundIpc: IpcHandler {
        target: "islandSound"
        function open(): bool { return root.showPreset("sound"); }
        function close(): void {
            if (root.currentPreset === "sound") root.dismiss();
        }
    }

    readonly property IpcHandler brightnessIpc: IpcHandler {
        target: "islandBrightness"
        function open(): bool {
            BrightnessSource.refresh();
            return root.showPreset("brightness");
        }
        function update(report: string): bool {
            if (!BrightnessSource.update(report))
                return false;
            if (root.currentPreset !== "brightness" || root.isTransient)
                return root.showPreset("brightness", "normal", Island.Settings.brightnessDisplayDurationMs);
            return true;
        }
        function close(): void {
            if (root.currentPreset === "brightness") root.dismiss();
        }
    }

    readonly property Timer dismissal: Timer {
        repeat: false
        onTriggered: root.dismiss()
    }

    readonly property Connections workspaceEvents: Connections {
        target: WorkspaceSource
        function onWorkspaceChanged(workspaceId, workspaceName) {
            if (root.currentState === "expanded"
                && ["appsearch", "clipboard", "wallpaper", "power"].includes(root.currentPreset))
                root.dismiss();
            if (root.currentState !== "expanded")
                root.showPreset("workspace", "normal", Island.Settings.workspaceDisplayDurationMs);
        }
    }

    readonly property Connections settingsChanges: Connections {
        target: Island.Settings
        function onPresentationStyleChanged() {
            if (!root.supportsState(root.currentPreset, root.currentState)) {
                if (root.currentPreset === "clipboard" || root.currentPreset === "wallpaper")
                    root.dismiss();
                else
                    root.runtime.state = "normal";
            }
        }
        function onDefaultPresetChanged() {
            if (!root.runtime.preset)
                root.runtime.state = "normal";
        }
    }
}
