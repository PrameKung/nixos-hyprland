pragma Singleton

import QtQuick
import Quickshell.Io

QtObject {
    id: root

    readonly property var presentationStyles: ["pill", "notch", "topbar"]
    readonly property var defaultPresets: ["clock", "notification", "workspace", "appsearch", "power", "sound"]

    readonly property string presentationStyle: preferences.presentationStyle ?? "pill"
    readonly property string defaultPreset: preferences.defaultPreset ?? "clock"
    readonly property int workspaceDisplayDurationMs: preferences.workspaceDisplayDurationMs ?? 2000
    readonly property string lockWallpaperPath: lockPreferences.wallpaperPath ?? ""
    readonly property url lockWallpaperSource: {
        const path = lockWallpaperPath;
        if (!path)
            return "";
        if (path.startsWith("file:"))
            return path;
        if (path.startsWith("/"))
            return "file://" + path;
        return Qt.resolvedUrl("../../" + path);
    }
    property var lockPreferences: ({})
    property var preferences: ({})
    property string errorMessage: ""

    function loadPreferences(source: string): void {
        try {
            const document = JSON.parse(source);
            if (!document || document.version !== 1)
                throw new Error("Unsupported settings version");
            const island = document.island ?? {};
            if (typeof island !== "object" || Array.isArray(island)
                || (island.presentationStyle !== undefined
                    && !presentationStyles.includes(island.presentationStyle))
                || (island.defaultPreset !== undefined
                    && !defaultPresets.includes(island.defaultPreset))
                || (island.workspaceDisplayDurationMs !== undefined
                    && (!Number.isInteger(island.workspaceDisplayDurationMs)
                        || island.workspaceDisplayDurationMs < 1
                        || island.workspaceDisplayDurationMs > 2147483647)))
                throw new Error("Invalid Island preferences");
            const lockScreen = document.lockScreen ?? {};
            if (typeof lockScreen !== "object" || Array.isArray(lockScreen)
                || (lockScreen.wallpaperPath !== undefined
                    && typeof lockScreen.wallpaperPath !== "string"))
                throw new Error("Invalid lock-screen preferences");
            lockPreferences = lockScreen;
            preferences = island;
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
        onFileChanged: reload()
        onLoaded: root.loadPreferences(text())
        onLoadFailed: error => {
            root.errorMessage = FileViewError.toString(error);
            console.warn("Island settings:", root.errorMessage);
        }
    }
}
