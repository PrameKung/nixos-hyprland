pragma Singleton

import QtQuick
import Quickshell.Hyprland

QtObject {
    function workspaceFor(screen) {
        return screen ? Hyprland.monitorFor(screen)?.activeWorkspace ?? null
            : Hyprland.focusedWorkspace;
    }
}
