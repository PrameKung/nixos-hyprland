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

    normalSize: Qt.size(Geometry.sliderPresetWidth, Geometry.pillCompactHeight)

    leftIcon: Component {
        Controls.Button {
            padding: 0
            background: null
            display: Controls.Button.IconOnly
            icon.width: Geometry.presetIconSize
            icon.height: Geometry.presetIconSize
            icon.color: Colors.iconPrimary
            icon.source: root.muted || root.volume === 0 ? "../../../assets/icons/volume-x 1.svg"
                : root.volume <= 0.55 ? "../../../assets/icons/volume-1 1.svg"
                : "../../../assets/icons/volume-2 1.svg"
            enabled: root.audio !== null
            Accessible.name: root.muted ? "Unmute output" : "Mute output"
            onClicked: root.audio.muted = !root.muted
        }
    }

    normalContent: Component {
        PercentageSlider {
            level: root.volume
            available: root.audio !== null
            zeroFill: root.muted
            label: "Output volume"
            onAdjusted: value => {
                if (root.audio) {
                    root.audio.volume = value;
                    if (root.muted)
                        root.audio.muted = false;
                }
            }
        }
    }
}
