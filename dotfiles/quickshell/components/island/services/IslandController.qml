pragma Singleton

import QtQuick
import Quickshell.Io
import ".." as Island

QtObject {
    id: root

    readonly property string currentPreset: runtime.preset || Island.Settings.defaultPreset
    readonly property string currentState: runtime.state
    readonly property bool isTransient: dismissal.running
    readonly property int workspacePopupDurationMs: Island.Settings.workspaceDisplayDurationMs

    // Runtime state is separate from persistent user preferences.
    readonly property QtObject runtime: QtObject {
        property string preset: ""
        property string state: "normal"
    }

    function supportsState(preset: string, state: string): bool {
        if (!Island.Settings.defaultPresets.includes(preset))
            return false;
        if (state === "normal")
            return true;
        if (preset === "appsearch" || preset === "power")
            return state === "expanded" && Island.Settings.presentationStyle !== "topbar";
        if (preset !== "test")
            return false;
        return state === "compact" ? Island.Settings.presentationStyle !== "notch"
            : state === "expanded" && Island.Settings.presentationStyle !== "topbar";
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

    readonly property Timer dismissal: Timer {
        repeat: false
        onTriggered: root.dismiss()
    }

    readonly property Connections workspaceEvents: Connections {
        target: WorkspaceSource
        function onWorkspaceChanged(workspaceId, workspaceName) {
            if (root.currentState === "expanded"
                && (root.currentPreset === "appsearch" || root.currentPreset === "power"))
                root.dismiss();
            if (root.currentState !== "expanded")
                root.showPreset("workspace", "normal", root.workspacePopupDurationMs);
        }
    }

    readonly property Connections settingsChanges: Connections {
        target: Island.Settings
        function onPresentationStyleChanged() {
            if (!root.supportsState(root.currentPreset, root.currentState))
                root.runtime.state = "normal";
        }
        function onDefaultPresetChanged() {
            if (!root.runtime.preset)
                root.runtime.state = "normal";
        }
    }
}
