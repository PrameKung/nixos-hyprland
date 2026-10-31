pragma Singleton

import QtQuick
import Quickshell.Hyprland

QtObject {
    id: root

    signal workspaceChanged(string workspaceId, string workspaceName)

    // workspacev2 contains both ID and name; avoid also handling the duplicate
    // legacy workspace event. Reading initial monitor data emits no popup.
    function handleEvent(name: string, data: string): bool {
        if (name !== "workspacev2")
            return false;
        const separator = data.indexOf(",");
        if (separator < 1)
            return false;
        workspaceChanged(data.slice(0, separator), data.slice(separator + 1));
        return true;
    }

    readonly property Connections events: Connections {
        target: Hyprland
        function onRawEvent(event) {
            root.handleEvent(event.name, event.data);
        }
    }

    function workspaceFor(screen) {
        return screen ? Hyprland.monitorFor(screen)?.activeWorkspace ?? null
            : Hyprland.focusedWorkspace;
    }
}
