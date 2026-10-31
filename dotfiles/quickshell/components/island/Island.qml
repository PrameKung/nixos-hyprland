pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "."
import "presets" as Presets
import "styles" as Styles

Scope {
    id: root

    readonly property var styleComponents: ({
        pill: pillStyle,
        notch: notchStyle,
        topbar: topBarStyle
    })

    Variants {
        model: Quickshell.screens

        Loader {
            id: styleLoader
            required property var modelData

            sourceComponent: root.styleComponents[Settings.presentationStyle]

            Binding {
                target: styleLoader.item
                property: "screen"
                value: styleLoader.modelData
                when: styleLoader.status === Loader.Ready
            }
        }
    }

    Component {
        id: pillStyle
        Styles.Pill {
            contentComponent: Settings.defaultPreset === "clock" ? clockPreset : null
        }
    }

    Component {
        id: notchStyle
        Styles.Notch {
            contentComponent: Settings.defaultPreset === "clock" ? clockPreset : null
        }
    }

    Component {
        id: topBarStyle
        Styles.TopBar {
            contentComponent: Settings.defaultPreset === "clock" ? clockPreset : null
        }
    }

    Component {
        id: clockPreset

        Presets.Clock {}
    }
}
