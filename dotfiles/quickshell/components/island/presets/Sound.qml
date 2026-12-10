pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic as Controls
import Quickshell.Services.Pipewire
import "../components"
import "../services" as Services
import "../theme"

Preset {
    id: root

    readonly property PwNodeAudio audio: Services.IslandController.soundAudio
    readonly property real volume: Math.min(1, Math.max(0, audio?.volume ?? 0))
    readonly property bool muted: audio?.muted ?? false

    normalSize: Qt.size(Geometry.soundWidth, Geometry.pillCompactHeight)

    leftIcon: Component {
        Controls.Button {
            padding: 0
            background: null
            display: Controls.Button.IconOnly
            icon.width: Geometry.presetIconSize
            icon.height: Geometry.presetIconSize
            icon.color: root.muted ? Colors.volumeMuted : Colors.iconPrimary
            icon.source: root.muted || root.volume === 0 ? "../../../assets/icons/volume-x 1.svg"
                : root.volume <= 0.55 ? "../../../assets/icons/volume-1 1.svg"
                : "../../../assets/icons/volume-2 1.svg"
            enabled: root.audio !== null
            Accessible.name: root.muted ? "Unmute output" : "Mute output"
            onClicked: root.audio.muted = !root.muted
        }
    }

    normalContent: Component {
        Item {
            Controls.Slider {
                id: slider
                property real fillFraction: root.muted ? 0 : visualPosition

                anchors {
                    left: parent.left
                    leftMargin: Geometry.soundTrackInset
                    right: percentage.left
                    rightMargin: Geometry.soundTrackInset
                    top: parent.top
                    bottom: parent.bottom
                }
                padding: 0
                enabled: root.audio !== null
                from: 0
                to: 1
                stepSize: 0.01
                Accessible.name: "Output volume"
                onMoved: {
                    if (root.audio) {
                        root.audio.volume = value;
                        if (root.muted)
                            root.audio.muted = false;
                    }
                }

                handle: Item {}

                // Sink updates can arrive between pointer moves.
                Binding on value {
                    when: !slider.pressed
                    value: root.volume
                    restoreMode: Binding.RestoreNone
                }

                Behavior on fillFraction {
                    enabled: !slider.pressed
                    NumberAnimation {
                        duration: Geometry.selectionMoveDuration
                        easing.type: Easing.OutCubic
                    }
                }

                background: Rectangle {
                    y: (slider.height - height) / 2
                    width: slider.width
                    height: Geometry.soundTrackHeight
                    radius: height / 2
                    color: Colors.soundTrack

                    Rectangle {
                        width: parent.width * slider.fillFraction
                        height: parent.height
                        radius: parent.radius
                        color: Colors.textPrimary
                    }
                }
            }

            Text {
                id: percentage
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: Geometry.soundPercentageWidth
                text: root.audio ? Math.round(slider.value * 100) : "—"
                font: Typography.soundPercentage
                color: root.muted ? Colors.volumeMuted : Colors.textPrimary
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
            }
        }
    }
}
