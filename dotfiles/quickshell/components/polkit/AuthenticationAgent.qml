import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Polkit

Scope {
    id: root

    function clearResponse() {
        responseInput.text = "";
    }

    function focusResponse() {
        if (agent.flow?.isResponseRequired)
            Qt.callLater(() => responseInput.forceActiveFocus());
    }

    function submitResponse() {
        if (!agent.flow?.isResponseRequired)
            return;

        agent.flow.submit(responseInput.text);
        root.clearResponse();
    }

    function cancelRequest() {
        if (agent.flow)
            agent.flow.cancelAuthenticationRequest();

        root.clearResponse();
    }

    PolkitAgent {
        id: agent

        onAuthenticationRequestStarted: {
            root.clearResponse();
            root.focusResponse();
        }
    }

    FloatingWindow {
        id: dialog

        visible: agent.isActive
        title: "Authentication Required"
        implicitWidth: 460
        implicitHeight: 330
        color: "#15181d"

        onVisibleChanged: {
            if (visible)
                root.focusResponse();
            else {
                if (agent.isActive)
                    root.cancelRequest();
                root.clearResponse();
            }
        }

        Rectangle {
            anchors.fill: parent
            color: "#15181d"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 14

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 14

                    Rectangle {
                        Layout.alignment: Qt.AlignTop
                        width: 42
                        height: 42
                        radius: 12
                        color: "#20242b"
                        border.width: 1
                        border.color: "#303640"

                        Text {
                            anchors.centerIn: parent
                            text: "!"
                            color: "#8ab4f8"
                            font.family: "Noto Sans Thai"
                            font.pixelSize: 22
                            font.weight: Font.Bold
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4

                        Text {
                            Layout.fillWidth: true
                            text: "Authentication required"
                            color: "#e6e9ef"
                            font.family: "Noto Sans Thai"
                            font.pixelSize: 17
                            font.weight: Font.DemiBold
                        }

                        Text {
                            Layout.fillWidth: true
                            text: agent.flow?.message || "An application is requesting additional privileges."
                            color: "#a6adc8"
                            font.family: "Noto Sans Thai"
                            font.pixelSize: 12
                            wrapMode: Text.Wrap
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: "#303640"
                }

                Text {
                    Layout.fillWidth: true
                    visible: (agent.flow?.actionId || "").length > 0
                    text: "Action: " + (agent.flow?.actionId || "")
                    color: "#737985"
                    font.family: "Noto Sans Thai"
                    font.pixelSize: 10
                    elide: Text.ElideMiddle
                }

                Text {
                    Layout.fillWidth: true
                    visible: (agent.flow?.supplementaryMessage || "").length > 0
                    text: agent.flow?.supplementaryMessage || ""
                    color: agent.flow?.supplementaryIsError ? "#f38ba8" : "#a6adc8"
                    font.family: "Noto Sans Thai"
                    font.pixelSize: 12
                    wrapMode: Text.Wrap
                }

                Text {
                    Layout.fillWidth: true
                    visible: agent.flow?.failed ?? false
                    text: "Authentication failed. Please try again."
                    color: "#f38ba8"
                    font.family: "Noto Sans Thai"
                    font.pixelSize: 12
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    visible: agent.flow?.isResponseRequired ?? false
                    spacing: 7

                    Text {
                        Layout.fillWidth: true
                        text: agent.flow?.inputPrompt || "Password:"
                        color: "#cdd1d8"
                        font.family: "Noto Sans Thai"
                        font.pixelSize: 12
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 42
                        radius: 9
                        color: "#20242b"
                        border.width: responseInput.activeFocus ? 2 : 1
                        border.color: responseInput.activeFocus ? "#8ab4f8" : "#303640"

                        TextInput {
                            id: responseInput

                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            verticalAlignment: TextInput.AlignVCenter
                            color: "#e6e9ef"
                            selectionColor: "#8ab4f8"
                            selectedTextColor: "#0b0d10"
                            font.family: "Noto Sans Thai"
                            font.pixelSize: 13
                            selectByMouse: true
                            clip: true
                            echoMode: agent.flow?.responseVisible
                                ? TextInput.Normal
                                : TextInput.Password
                            onAccepted: root.submitResponse()
                        }
                    }
                }

                Item {
                    Layout.fillHeight: true
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 9

                    Item {
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        width: 88
                        height: 36
                        radius: 9
                        color: cancelMouse.containsMouse ? "#303640" : "#20242b"
                        border.width: 1
                        border.color: "#303640"

                        Text {
                            anchors.centerIn: parent
                            text: "Cancel"
                            color: "#cdd1d8"
                            font.family: "Noto Sans Thai"
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }

                        MouseArea {
                            id: cancelMouse

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.cancelRequest()
                        }
                    }

                    Rectangle {
                        width: 108
                        height: 36
                        radius: 9
                        color: authenticateMouse.containsMouse ? "#a7c7fa" : "#8ab4f8"
                        opacity: agent.flow?.isResponseRequired ? 1 : 0.45

                        Text {
                            anchors.centerIn: parent
                            text: "Authenticate"
                            color: "#0b0d10"
                            font.family: "Noto Sans Thai"
                            font.pixelSize: 12
                            font.weight: Font.Bold
                        }

                        MouseArea {
                            id: authenticateMouse

                            anchors.fill: parent
                            enabled: agent.flow?.isResponseRequired ?? false
                            hoverEnabled: true
                            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                            onClicked: root.submitResponse()
                        }
                    }
                }
            }
        }

        Connections {
            target: agent.flow

            function onIsResponseRequiredChanged() {
                root.clearResponse();
                root.focusResponse();
            }

            function onAuthenticationFailed() {
                root.clearResponse();
                root.focusResponse();
            }

            function onAuthenticationSucceeded() {
                root.clearResponse();
            }

            function onAuthenticationRequestCancelled() {
                root.clearResponse();
            }
        }
    }
}
