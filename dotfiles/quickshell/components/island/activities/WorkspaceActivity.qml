import QtQuick
import Quickshell
import Quickshell.Hyprland

Scope {
    id: root

    required property var screen

    property bool activityEnabled: true
    property int eventDuration: 1000
    property int eventPriority: 10

    signal triggered(var eventData)

    readonly property var monitor: Hyprland.monitorFor(screen)
    property int lastWorkspaceId: -1
    property bool trackingReady: false

    function syncWorkspace(): void {
        const workspaceId = monitor?.activeWorkspace?.id ?? -1;
        lastWorkspaceId = workspaceId;
        trackingReady = workspaceId !== -1;
    }

    function emitWorkspaceEvent(): void {
        const workspace = monitor?.activeWorkspace;
        const workspaceId = workspace?.id ?? -1;

        if (!trackingReady) {
            syncWorkspace();
            return;
        }

        if (workspaceId === -1 || workspaceId === lastWorkspaceId)
            return;

        lastWorkspaceId = workspaceId;

        if (!activityEnabled)
            return;

        const workspaceName = workspace?.name ?? String(workspaceId);
        const screenName = screen?.name ?? "unknown";

        triggered({
            preset: "workspace",
            duration: eventDuration,
            priority: eventPriority,
            dedupeKey: `workspace:${screenName}`,
            payload: {
                workspaceId,
                workspaceName
            }
        });
    }

    Component.onCompleted: syncWorkspace()
    onMonitorChanged: syncWorkspace()

    Connections {
        target: root.monitor

        function onActiveWorkspaceChanged(): void {
            root.emitWorkspaceEvent();
        }
    }
}
