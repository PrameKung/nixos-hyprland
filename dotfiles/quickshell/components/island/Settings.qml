pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root

    readonly property var presentationStyles: ["pill", "notch", "topbar"]
    readonly property var defaultPresets: ["clock", "notification", "workspace", "appsearch", "power", "sound", "brightness"]

    readonly property string presentationStyle: preferences.presentationStyle ?? "pill"
    readonly property string defaultPreset: preferences.defaultPreset ?? "clock"
    readonly property int workspaceDisplayDurationMs: preferences.workspaceDisplayDurationMs ?? 2000
    readonly property int soundDisplayDurationMs: preferences.soundDisplayDurationMs ?? 2000
    readonly property int brightnessDisplayDurationMs: preferences.brightnessDisplayDurationMs ?? 1500
    readonly property int notificationDisplayDurationMs: preferences.notificationDisplayDurationMs ?? 5000
    readonly property int destructiveHoldDurationMs: preferences.destructiveHoldDurationMs ?? 700
    readonly property int passwordMaskDelayMs: lockPreferences.passwordMaskDelayMs ?? 0
    readonly property string wallpaperDirectory: preferences.wallpaperDirectory
        ?? Quickshell.env("HOME") + "/Pictures/wallpapers"
    readonly property string lockWallpaperPath: lockPreferences.wallpaperPath ?? ""
    readonly property url lockWallpaperSource: {
        const path = lockWallpaperPath;
        if (!path)
            return "";
        if (path.startsWith("file:"))
            return path;
        if (path.startsWith("/"))
            return "file://" + path.split("/").map(encodeURIComponent).join("/");
        return Qt.resolvedUrl("../../" + path);
    }
    property var lockPreferences: ({})
    property var preferences: ({})
    property string errorMessage: ""
    property bool wallpaperPathSaved: false

    function validDuration(value, minimum = 1): bool {
        return value === undefined
            || (Number.isInteger(value) && value >= minimum && value <= 2147483647);
    }

    function parsePreferences(source: string): var {
        const document = JSON.parse(source);
        if (!document || document.version !== 1)
            throw new Error("Unsupported settings version");
        const island = document.island ?? {};
        if (typeof island !== "object" || Array.isArray(island)
            || (island.presentationStyle !== undefined
                && !presentationStyles.includes(island.presentationStyle))
            || (island.defaultPreset !== undefined
                && !defaultPresets.includes(island.defaultPreset))
            || (island.wallpaperDirectory !== undefined
                && (typeof island.wallpaperDirectory !== "string" || !island.wallpaperDirectory.startsWith("/")))
            || !validDuration(island.workspaceDisplayDurationMs)
            || !validDuration(island.soundDisplayDurationMs)
            || !validDuration(island.brightnessDisplayDurationMs)
            || !validDuration(island.notificationDisplayDurationMs)
            || !validDuration(island.destructiveHoldDurationMs))
            throw new Error("Invalid Island preferences");
        const lockScreen = document.lockScreen ?? {};
        if (typeof lockScreen !== "object" || Array.isArray(lockScreen)
            || (lockScreen.wallpaperPath !== undefined
                && typeof lockScreen.wallpaperPath !== "string")
            || !validDuration(lockScreen.passwordMaskDelayMs, 0))
            throw new Error("Invalid lock-screen preferences");
        return document;
    }

    function saveLockWallpaper(path: string): bool {
        try {
            settingsFile.reload();
            settingsFile.waitForJob();
            const document = parsePreferences(settingsFile.text());
            if (document.lockScreen?.wallpaperPath === path)
                return true;

            document.lockScreen = document.lockScreen ?? {};
            document.lockScreen.wallpaperPath = path;
            const source = JSON.stringify(document, null, 2) + "\n";
            wallpaperPathSaved = false;
            settingsFile.setText(source);
            if (wallpaperPathSaved)
                loadPreferences(source);
            return wallpaperPathSaved;
        } catch (error) {
            console.warn("Island settings:", error);
            return false;
        }
    }

    function loadPreferences(source: string): void {
        try {
            const document = parsePreferences(source);
            lockPreferences = document.lockScreen ?? {};
            preferences = document.island ?? {};
            errorMessage = "";
        } catch (error) {
            // Keep the last valid preferences while the file is being edited.
            errorMessage = String(error);
            console.warn("Island settings:", errorMessage);
        }
    }

    readonly property FileView settingsFile: FileView {
        // Resolve relative to this file, independent of the launching shell.
        path: Qt.resolvedUrl("../../settings.json")
        watchChanges: true
        blockWrites: true
        atomicWrites: true
        onSaved: root.wallpaperPathSaved = true
        onSaveFailed: error => console.warn("Island settings:", FileViewError.toString(error))
        onFileChanged: reload()
        onLoaded: root.loadPreferences(text())
        onLoadFailed: error => {
            root.errorMessage = FileViewError.toString(error);
            console.warn("Island settings:", root.errorMessage);
        }
    }
}
