pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import "../island/theme" as Theme

Item {
    id: root

    property real revealProgress: 1
    property url wallpaper: ""
    property date date: new Date()
    property string userName: ""
    property string statusMessage: ""
    property bool statusIsError: false
    property bool responseRequired: false
    property bool responseVisible: false
    property bool enteringPassword: false

    // Quickshell.fig: 184:133, 185:151, 185:158 and 185:328/330.
    readonly property real contentSlideDistance: 24
    readonly property real wallpaperBlur: 36
    readonly property real edgeInset: 96
    readonly property real horizontalInset: 64
    readonly property real promptWidth: 232
    readonly property real promptHeight: 25

    signal passwordEdited()
    signal submitted(string response)

    function clearInput() {
        passwordInput.clear();
    }

    function focusInput() {
        passwordInput.forceActiveFocus();
    }

    function reset() {
        clearInput();
        enteringPassword = false;
    }

    // Keep a configured but missing/loading wallpaper opaque.
    Rectangle {
        anchors.fill: parent
        visible: root.wallpaper.toString().length > 0
        opacity: root.revealProgress
        color: Theme.Colors.islandBg
    }

    Image {
        id: background
        anchors.fill: parent
        source: root.wallpaper
        fillMode: Image.PreserveAspectCrop
        visible: false
    }

    MultiEffect {
        anchors.fill: parent
        visible: background.status === Image.Ready
        source: background
        blurEnabled: true
        blurMax: root.wallpaperBlur
        blur: root.revealProgress
        opacity: root.revealProgress
        autoPaddingEnabled: false
    }

    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: 0.10 * root.revealProgress
    }

    Column {
        opacity: root.revealProgress
        anchors.top: parent.top
        anchors.topMargin: root.edgeInset - root.contentSlideDistance * (1 - root.revealProgress)
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.max(0, parent.width - root.horizontalInset * 2)
        spacing: 0

        Text {
            width: parent.width
            height: 29
            text: Qt.formatDateTime(root.date, "dddd, MMMM d")
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignHCenter
            color: Theme.Colors.textPrimary
            font.family: Theme.Typography.family
            font.pixelSize: 24
            font.weight: Font.Medium
            elide: Text.ElideRight
        }

        Text {
            width: parent.width
            height: 155
            text: Qt.formatDateTime(root.date, "HH:mm")
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignHCenter
            color: Theme.Colors.textPrimary
            font.family: Theme.Typography.family
            font.pixelSize: 128
            font.weight: Font.DemiBold
        }
    }

    Column {
        opacity: root.revealProgress
        id: credentials
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.edgeInset - root.contentSlideDistance * (1 - root.revealProgress)
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(root.promptWidth, parent.width)
        spacing: 8

        Text {
            width: parent.width
            height: 19
            text: root.userName
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignHCenter
            color: Theme.Colors.textPrimary
            font.family: Theme.Typography.family
            font.pixelSize: 16
            font.weight: Font.Bold
            elide: Text.ElideRight
        }

        Item {
            width: parent.width
            height: root.promptHeight

            TextInput {
                id: passwordInput
                anchors.fill: parent
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                verticalAlignment: TextInput.AlignVCenter
                horizontalAlignment: TextInput.AlignHCenter
                readOnly: !root.responseRequired
                opacity: root.statusIsError ? 0 : 1
                color: Theme.Colors.textMuted
                selectionColor: Theme.Colors.textMuted
                selectedTextColor: Theme.Colors.textPrimary
                font: Theme.Typography.body
                echoMode: root.responseVisible ? TextInput.Normal : TextInput.Password
                passwordCharacter: "•"
                passwordMaskDelay: 0
                selectByMouse: true
                clip: true
                activeFocusOnTab: true
                onTextEdited: {
                    if (text.length > 0)
                        root.passwordEdited();
                }
                onAccepted: {
                    if (root.enteringPassword && root.responseRequired && text.length > 0)
                        root.submitted(text);
                }
                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Escape) {
                        root.reset();
                        event.accepted = true;
                    } else if (!root.enteringPassword && event.key !== Qt.Key_Tab
                               && event.key !== Qt.Key_Shift && event.key !== Qt.Key_Control
                               && event.key !== Qt.Key_Alt && event.key !== Qt.Key_Meta) {
                        root.enteringPassword = true;
                        // Printable first key continues into the input without being lost.
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                width: Math.min(Math.max(parent.width, implicitWidth),
                    Math.max(0, root.width - root.horizontalInset * 2))
                height: parent.height
                visible: root.statusIsError || !root.enteringPassword
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignHCenter
                text: root.statusIsError ? root.statusMessage : "Press any key to enter password"
                textFormat: Text.PlainText
                color: root.statusIsError ? Theme.Colors.volumeMuted : Theme.Colors.textMuted
                font: Theme.Typography.body
                elide: Text.ElideRight
            }

            TapHandler {
                onTapped: {
                    root.enteringPassword = true;
                    root.focusInput();
                }
            }
        }
    }

    Text {
        opacity: root.revealProgress
        anchors.top: credentials.bottom
        anchors.topMargin: 8
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.max(0, parent.width - root.horizontalInset * 2)
        visible: !root.statusIsError && root.enteringPassword && !root.responseRequired
        text: root.statusMessage
        textFormat: Text.PlainText
        horizontalAlignment: Text.AlignHCenter
        color: Theme.Colors.textMuted
        font: Theme.Typography.body
        wrapMode: Text.Wrap
    }

    Component.onCompleted: focusInput()
}
