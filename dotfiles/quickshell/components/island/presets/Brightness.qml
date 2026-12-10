pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic as Controls
import "../components"
import "../services" as Services
import "../theme"

Preset {
    normalSize: Qt.size(Geometry.sliderPresetWidth, Geometry.pillCompactHeight)
    Component.onCompleted: {
        if (Services.BrightnessSource.level < 0)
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
            icon.source: "../../../assets/icons/sun 1.svg"
        }
    }

    normalContent: Component {
        PercentageSlider {
            level: Services.BrightnessSource.level
            available: level >= 0
            label: "Display brightness"
            commitOnRelease: true
            onAdjusted: value => Services.BrightnessSource.setLevel(value)
        }
    }
}
