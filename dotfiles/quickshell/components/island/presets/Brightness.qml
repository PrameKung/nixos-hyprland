pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic as Controls
import "../components"
import "../services" as Services
import "../theme"

Preset {
    id: root

    readonly property real level: Services.BrightnessSource.level
    normalSize: Qt.size(Geometry.sliderPresetWidth, Geometry.pillCompactHeight)
    Component.onCompleted: {
        if (root.level < 0)
            Services.BrightnessSource.refresh();
    }

    leftIcon: Component {
        Controls.Button {
            padding: 0
            background: null
            display: Controls.Button.IconOnly
            enabled: false
            icon.width: Geometry.presetIconSize
            icon.height: Geometry.presetIconSize
            icon.color: Colors.iconPrimary
            icon.source: root.level <= 1 / 3 ? "../../../assets/icons/sun-dim 1.svg"
                : root.level <= 2 / 3 ? "../../../assets/icons/sun-medium 1.svg"
                : "../../../assets/icons/sun 1.svg"
        }
    }

    normalContent: Component {
        PercentageSlider {
            level: root.level
            available: level >= 0
            label: "Display brightness"
            commitOnRelease: true
            onAdjusted: value => Services.BrightnessSource.setLevel(value)
        }
    }
}
