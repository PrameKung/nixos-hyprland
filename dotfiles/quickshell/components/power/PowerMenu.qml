pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import "../island/animations" as IslandAnimations

PanelWindow {
    id: root

    property bool opened: false
    property string pendingAction: ""
    property string pendingLabel: ""
    property color pendingColor: "#8ab4f8"
    property string errorMessage: ""

    property var targetScreen: Quickshell.screens[0]
    readonly property var actions: [
        { action: "poweroff", shortcut: "1", icon: "⏻", label: "Shut down", detail: "ปิดเครื่อง", color: "#f38ba8" },
        { action: "reboot", shortcut: "2", icon: "↻", label: "Restart", detail: "เริ่มระบบใหม่", color: "#fab387" },
        { action: "lock", shortcut: "3", icon: "󰌾", label: "Lock", detail: "ล็อกหน้าจอ", color: "#a6e3a1" },
        { action: "logout", shortcut: "4", icon: "󰍃", label: "Exit WM", detail: "ออกจาก Hyprland", color: "#f9e2af" }
    ]

    function focusedScreen(): var {
        const monitor = Hyprland.focusedMonitor;
        if (monitor !== null) {
            const matchedScreen = Quickshell.screens.find(candidate => candidate.name === monitor.name);
            if (matchedScreen !== undefined)
                return matchedScreen;
        }

        return Quickshell.screens[0];
    }

    function open(): void {
        clearPendingAction();
        targetScreen = focusedScreen();
        opened = true;
        menuPanel.y = -menuPanel.height - 24;
        Qt.callLater(() => {
            menuPanel.y = 88;
            keyboardScope.forceActiveFocus();
        });
    }

    function close(): void {
        opened = false;
    }

    function toggle(): void {
        if (opened)
            close();
        else
            open();
    }

    function requestAction(index): void {
        const entry = actions[index];
        if (!entry)
            return;

        pendingAction = entry.action;
        pendingLabel = entry.label;
        pendingColor = entry.color;
        errorMessage = "";
    }

    function clearPendingAction(): void {
        pendingAction = "";
        pendingLabel = "";
        pendingColor = "#8ab4f8";
        errorMessage = "";
    }

    function executePendingAction(): void {
        let command = [];

        switch (pendingAction) {
        case "lock":
            command = ["qs", "ipc", "call", "lock", "lock"];
            break;
        case "logout":
            command = ["hyprctl", "dispatch", "exit"];
            break;
        case "reboot":
            command = ["systemctl", "reboot"];
            break;
        case "poweroff":
            command = ["systemctl", "poweroff"];
            break;
        default:
            return;
        }

        errorMessage = "";
        actionProcess.exec(command);
        close();
    }

    screen: targetScreen
    visible: opened
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    focusable: true
    WlrLayershell.namespace: "quickshell-power-menu"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    IpcHandler {
        target: "powerMenu"

        function toggle(): void { root.toggle(); }
        function open(): void { root.open(); }
        function close(): void { root.close(); }
    }

    Process {
        id: actionProcess

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                root.errorMessage = "ทำรายการไม่สำเร็จ (exit " + exitCode + ")";
                root.opened = true;
                keyboardScope.forceActiveFocus();
            }
        }
    }

    Rectangle {
        anchors.fill: parent

        gradient: Gradient {
            GradientStop { position: 0.0; color: "#b80b0d10" }
            GradientStop { position: 0.25; color: "#b40b0d10" }
            GradientStop { position: 0.5; color: "#b00b0d10" }
            GradientStop { position: 0.75; color: "#ac0b0d10" }
            GradientStop { position: 1.0; color: "#a80b0d10" }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.close()
        }
    }

    FocusScope {
        id: keyboardScope

        anchors.fill: parent
        focus: true

        Keys.onEscapePressed: root.close()
        Keys.onPressed: event => {
            if (event.key >= Qt.Key_1 && event.key <= Qt.Key_4) {
                root.requestAction(event.key - Qt.Key_1);
                event.accepted = true;
            } else if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                       && root.pendingAction.length > 0) {
                root.executePendingAction();
                event.accepted = true;
            }
        }
    }

    Rectangle {
        id: menuPanel

        y: -height - 24
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(parent.width - 48, 760)
        height: root.pendingAction.length > 0 || root.errorMessage.length > 0 ? 226 : 178
        radius: 22
        color: "#f215181d"
        border.width: 1
        border.color: "#4dffffff"

        Behavior on y {
            IslandAnimations.PresetTransition {}
        }

        Behavior on height {
            IslandAnimations.PresetTransition {}
        }

        MouseArea {
            anchors.fill: parent
            onClicked: mouse => mouse.accepted = true
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 14

            RowLayout {
                Layout.fillWidth: true

                Text {
                    Layout.fillWidth: true
                    text: "Power Menu"
                    color: "#e6e9ef"
                    font.family: "Noto Sans"
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                }

                Text {
                    text: root.pendingAction.length > 0 ? "Enter เพื่อยืนยัน  •  Esc เพื่อปิด" : "กด 1–4 เพื่อเลือก  •  Esc เพื่อปิด"
                    color: "#8b919b"
                    font.family: "Noto Sans"
                    font.pixelSize: 11
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Repeater {
                    model: root.actions

                    delegate: Rectangle {
                        id: actionCard

                        required property var modelData
                        required property int index

                        Layout.fillWidth: true
                        Layout.preferredHeight: 100
                        radius: 14
                        color: root.pendingAction === modelData.action
                            ? "#303640"
                            : (actionMouse.containsMouse ? "#292e36" : "#20242b")
                        border.width: root.pendingAction === modelData.action ? 2 : 1
                        border.color: root.pendingAction === modelData.action ? modelData.color : "#303640"

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 3

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: actionCard.modelData.icon
                                color: actionCard.modelData.color
                                font.family: "Noto Sans, Symbols Nerd Font"
                                font.pixelSize: 25
                            }

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: actionCard.modelData.shortcut + "  " + actionCard.modelData.label
                                color: "#e6e9ef"
                                font.family: "Noto Sans"
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                            }

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: actionCard.modelData.detail
                                color: "#8b919b"
                                font.family: "Noto Sans"
                                font.pixelSize: 10
                            }
                        }

                        MouseArea {
                            id: actionMouse

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.requestAction(actionCard.index)
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                visible: root.pendingAction.length > 0 || root.errorMessage.length > 0
                spacing: 10

                Text {
                    Layout.fillWidth: true
                    text: root.errorMessage.length > 0
                        ? root.errorMessage
                        : "ยืนยัน " + root.pendingLabel + " ตอนนี้หรือไม่?"
                    color: root.errorMessage.length > 0 ? "#f38ba8" : "#cdd1d8"
                    font.family: "Noto Sans"
                    font.pixelSize: 12
                }

                Rectangle {
                    implicitWidth: 80
                    implicitHeight: 34
                    radius: 9
                    color: cancelMouse.containsMouse ? "#303640" : "#20242b"
                    border.width: 1
                    border.color: "#303640"

                    Text {
                        anchors.centerIn: parent
                        text: "Cancel"
                        color: "#cdd1d8"
                        font.family: "Noto Sans"
                        font.pixelSize: 11
                    }

                    MouseArea {
                        id: cancelMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.clearPendingAction()
                    }
                }

                Rectangle {
                    implicitWidth: 92
                    implicitHeight: 34
                    radius: 9
                    color: confirmMouse.containsMouse ? Qt.lighter(root.pendingColor, 1.12) : root.pendingColor
                    opacity: root.pendingAction.length > 0 ? 1 : 0.4

                    Text {
                        anchors.centerIn: parent
                        text: "Confirm"
                        color: "#0b0d10"
                        font.family: "Noto Sans"
                        font.pixelSize: 11
                        font.weight: Font.Bold
                    }

                    MouseArea {
                        id: confirmMouse
                        anchors.fill: parent
                        enabled: root.pendingAction.length > 0
                        hoverEnabled: true
                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: root.executePendingAction()
                    }
                }
            }
        }
    }
}
