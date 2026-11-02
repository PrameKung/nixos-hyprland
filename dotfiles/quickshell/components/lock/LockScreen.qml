pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import Quickshell.Wayland
import "../island" as Island

Scope {
    id: root

    property string statusMessage: "ใส่รหัสผ่านเพื่อปลดล็อก"
    property bool statusIsError: false
    property bool unlocking: false
    property real revealProgress: 0
    readonly property int fadeDuration: 300

    signal clearInputs()
    signal focusRequested()

    function startAuthentication() {
        if (!sessionLock.locked || pam.active)
            return;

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
        revealProgress = 0;
        sessionLock.locked = true;
        Qt.callLater(() => {
            revealAnimation.restart();
            startAuthentication();
        });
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

    // Keep the session lock held throughout the authenticated exit transition.
    NumberAnimation {
        id: revealAnimation
        target: root
        property: "revealProgress"
        to: root.unlocking ? 0 : 1
        duration: root.fadeDuration
        easing.type: Easing.OutCubic
        onFinished: {
            if (root.unlocking) {
                sessionLock.locked = false;
                root.unlocking = false;
            }
        }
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
                root.unlocking = true;
                revealAnimation.restart();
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

            color: "transparent"

            SystemClock {
                id: clock
                precision: SystemClock.Minutes
            }

            LockContent {
                id: content
                anchors.fill: parent
                revealProgress: root.revealProgress
                wallpaper: Island.Settings.lockWallpaperSource
                date: clock.date
                userName: Quickshell.env("USER") || "pramekung"
                statusMessage: root.statusMessage
                statusIsError: root.statusIsError
                responseRequired: pam.responseRequired && !root.unlocking
                responseVisible: pam.responseVisible
                onSubmitted: response => root.submit(response)
            }

            onVisibleChanged: {
                if (visible) {
                    content.reset();
                    Qt.callLater(() => content.focusInput());
                }
            }

            Connections {
                target: root

                function onClearInputs() {
                    content.clearInput();
                }

                function onFocusRequested() {
                    Qt.callLater(() => content.focusInput());
                }
            }
        }
    }
}
