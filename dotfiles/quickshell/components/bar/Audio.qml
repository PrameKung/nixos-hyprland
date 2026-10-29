import QtQuick
import Quickshell.Services.Pipewire
import "../audio" as AudioComponents

Rectangle {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool available: sink?.audio !== null && sink?.audio !== undefined
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property int percentage: available ? Math.round(sink.audio.volume * 100) : 0

    function adjustVolume(delta) {
        if (!available)
            return;

        sink.audio.volume = Math.max(0, Math.min(1.5, sink.audio.volume + delta));
        if (delta > 0 && sink.audio.muted)
            sink.audio.muted = false;
    }

    implicitWidth: audioRow.implicitWidth + 12
    implicitHeight: 28
    radius: 8
    color: audioMouse.containsMouse || audioMenu.visible ? "#303640" : "#20242b"

    PwObjectTracker {
        objects: [root.sink]
    }

    Row {
        id: audioRow

        anchors.centerIn: parent
        spacing: 6

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 7
            height: 7
            radius: 4
            color: !root.available ? "#737985"
                 : root.muted ? "#f38ba8"
                 : "#8ab4f8"
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: !root.available ? "Audio --"
                : root.muted ? "Muted"
                : "Audio " + root.percentage + "%"
            color: root.muted ? "#f38ba8" : "#e6e9ef"
            font.family: "Noto Sans"
            font.pixelSize: 12
            font.weight: Font.DemiBold
        }
    }

    MouseArea {
        id: audioMouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onClicked: mouse => {
            if (mouse.button === Qt.MiddleButton && root.available)
                root.sink.audio.muted = !root.sink.audio.muted;
            else
                audioMenu.visible = !audioMenu.visible;
        }
        onWheel: wheel => root.adjustVolume(wheel.angleDelta.y > 0 ? 0.05 : -0.05)
    }

    AudioComponents.AudioMenu {
        id: audioMenu

        anchorItem: root
    }
}
