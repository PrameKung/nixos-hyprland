import QtQuick
import Quickshell.Hyprland

Rectangle {
    id: root

    required property var screen

    readonly property var monitor: Hyprland.monitorFor(screen)

    function workspaceFor(workspaceId) {
        const workspaces = Hyprland.workspaces.values;

        for (let index = 0; index < workspaces.length; index++) {
            if (workspaces[index].id === workspaceId)
                return workspaces[index];
        }

        return null;
    }

    implicitWidth: workspaceRow.implicitWidth + 8
    implicitHeight: 28
    radius: 8
    color: "#20242b"

    Row {
        id: workspaceRow

        anchors.centerIn: parent
        spacing: 2

        Repeater {
            model: 5

            delegate: Rectangle {
                id: workspaceButton

                required property int index

                readonly property int workspaceId: index + 1
                readonly property var hyprWorkspace: root.workspaceFor(workspaceId)
                readonly property bool active: root.monitor?.activeWorkspace?.id === workspaceId
                readonly property bool occupied: hyprWorkspace !== null
                readonly property bool urgent: hyprWorkspace?.urgent ?? false

                width: 26
                height: 24
                radius: 7
                color: active ? "#8ab4f8"
                              : urgent ? "#f38ba8"
                              : workspaceMouse.containsMouse ? "#303640"
                              : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: workspaceButton.workspaceId
                    color: workspaceButton.active ? "#0b0d10"
                         : workspaceButton.urgent ? "#0b0d10"
                         : workspaceButton.occupied ? "#e6e9ef"
                         : "#737985"
                    font.family: "Noto Sans"
                    font.pixelSize: 12
                    font.weight: workspaceButton.active || workspaceButton.occupied
                                 ? Font.DemiBold
                                 : Font.Medium
                }

                MouseArea {
                    id: workspaceMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Hyprland.dispatch("workspace " + workspaceButton.workspaceId)
                }
            }
        }
    }
}
