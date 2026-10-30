pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "."
import "presets" as Presets
import "styles" as Styles

Scope {
    Variants {
        // Other presentation styles will supply their own windows when added.
        model: Settings.presentationStyle === "pill" ? Quickshell.screens : []

        Styles.Pill {
            required property var modelData

            screen: modelData
            contentComponent: Settings.defaultPreset === "clock" ? clockPreset : null
        }
    }

    Component {
        id: clockPreset

        Presets.Clock {}
    }
}
