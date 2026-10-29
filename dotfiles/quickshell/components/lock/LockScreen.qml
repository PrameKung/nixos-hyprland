pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import Quickshell.Wayland

Scope {
    id: root

    property string statusMessage: "ใส่รหัสผ่านเพื่อปลดล็อก"
    property bool statusIsError: false

    signal clearInputs()
    signal focusRequested()

    function startAuthentication() {
        if (!sessionLock.locked || pam.active)
            return;

        statusMessage = "ใส่รหัสผ่านเพื่อปลดล็อก";
        statusIsError = false;

        if (!pam.start()) {
            statusMessage = "เริ่มการยืนยันตัวตนไม่ได้";
            statusIsError = true;
        }
    }

    function lock() {
        if (sessionLock.locked)
            return;

        clearInputs();
        statusMessage = "ใส่รหัสผ่านเพื่อปลดล็อก";
        statusIsError = false;
        sessionLock.locked = true;
        Qt.callLater(startAuthentication);
    }

    function submit(response) {
        if (!sessionLock.locked || !pam.responseRequired || response.length === 0)
            return;

        statusMessage = "กำลังตรวจสอบ…";
        statusIsError = false;
        pam.respond(response);
        clearInputs();
    }

    function retryAuthentication(message) {
        statusMessage = message;
        statusIsError = true;
        clearInputs();
        Qt.callLater(startAuthentication);
    }

    IpcHandler {
        target: "lock"

        function lock(): void {
            root.lock();
        }

        function isLocked(): bool {
            return sessionLock.locked;
        }
    }

    PamContext {
        id: pam

        config: "quickshell"

        onPamMessage: {
            if (message.length > 0) {
                root.statusMessage = message;
                root.statusIsError = messageIsError;
            }

            if (responseRequired)
                root.focusRequested();
        }

        onCompleted: result => {
            if (result === PamResult.Success) {
                root.clearInputs();
                sessionLock.locked = false;
                root.statusMessage = "ใส่รหัสผ่านเพื่อปลดล็อก";
                root.statusIsError = false;
            } else if (result === PamResult.MaxTries) {
                root.retryAuthentication("ลองหลายครั้งเกินไป กรุณารอสักครู่แล้วลองใหม่");
            } else {
                root.retryAuthentication("รหัสผ่านไม่ถูกต้อง กรุณาลองใหม่");
            }
        }

        onError: error => {
            root.retryAuthentication("ยืนยันตัวตนไม่ได้: " + PamError.toString(error));
        }
    }

    WlSessionLock {
        id: sessionLock

        locked: false

        WlSessionLockSurface {
            id: lockSurface

            color: "#0b0d10"

            SystemClock {
                id: clock
                precision: SystemClock.Seconds
            }

            Rectangle {
                anchors.fill: parent
                color: "#0b0d10"

                Rectangle {
                    anchors.centerIn: parent
                    width: Math.min(parent.width - 48, 420)
                    height: 360
                    radius: 18
                    color: "#15181d"
                    border.width: 1
                    border.color: "#303640"

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 28
                        spacing: 14

                        Text {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: Qt.formatDateTime(clock.date, "HH:mm")
                            color: "#e6e9ef"
                            font.family: "Noto Sans"
                            font.pixelSize: 54
                            font.weight: Font.Medium
                        }

                        Text {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: Qt.formatDateTime(clock.date, "dddd, d MMMM yyyy")
                            color: "#a6adc8"
                            font.family: "Noto Sans"
                            font.pixelSize: 13
                        }

                        Item {
                            Layout.fillHeight: true
                        }

                        Text {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: Quickshell.env("USER") || "pramekung"
                            color: "#e6e9ef"
                            font.family: "Noto Sans"
                            font.pixelSize: 16
                            font.weight: Font.DemiBold
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            height: 44
                            radius: 10
                            color: "#20242b"
                            border.width: passwordInput.activeFocus ? 2 : 1
                            border.color: passwordInput.activeFocus ? "#8ab4f8" : "#303640"

                            TextInput {
                                id: passwordInput

                                anchors.fill: parent
                                anchors.leftMargin: 13
                                anchors.rightMargin: 13
                                verticalAlignment: TextInput.AlignVCenter
                                enabled: pam.responseRequired
                                color: "#e6e9ef"
                                selectionColor: "#8ab4f8"
                                selectedTextColor: "#0b0d10"
                                font.family: "Noto Sans"
                                font.pixelSize: 14
                                echoMode: pam.responseVisible ? TextInput.Normal : TextInput.Password
                                passwordCharacter: "●"
                                selectByMouse: true
                                clip: true
                                onAccepted: root.submit(text)

                                Text {
                                    anchors.fill: parent
                                    verticalAlignment: Text.AlignVCenter
                                    visible: passwordInput.text.length === 0
                                    text: pam.responseRequired ? "Password" : "Please wait…"
                                    color: "#737985"
                                    font: passwordInput.font
                                }
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: root.statusMessage
                            color: root.statusIsError ? "#f38ba8" : "#8b919b"
                            font.family: "Noto Sans"
                            font.pixelSize: 11
                            wrapMode: Text.Wrap
                        }

                        Rectangle {
                            Layout.alignment: Qt.AlignHCenter
                            width: 116
                            height: 38
                            radius: 9
                            color: unlockMouse.containsMouse ? "#a7c7fa" : "#8ab4f8"
                            opacity: pam.responseRequired && passwordInput.text.length > 0 ? 1 : 0.45

                            Text {
                                anchors.centerIn: parent
                                text: "Unlock"
                                color: "#0b0d10"
                                font.family: "Noto Sans"
                                font.pixelSize: 12
                                font.weight: Font.Bold
                            }

                            MouseArea {
                                id: unlockMouse

                                anchors.fill: parent
                                enabled: pam.responseRequired && passwordInput.text.length > 0
                                hoverEnabled: true
                                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                                onClicked: root.submit(passwordInput.text)
                            }
                        }
                    }
                }
            }

            onVisibleChanged: {
                if (visible)
                    Qt.callLater(() => passwordInput.forceActiveFocus());
            }

            Connections {
                target: root

                function onClearInputs() {
                    passwordInput.text = "";
                }

                function onFocusRequested() {
                    Qt.callLater(() => passwordInput.forceActiveFocus());
                }
            }
        }
    }
}
