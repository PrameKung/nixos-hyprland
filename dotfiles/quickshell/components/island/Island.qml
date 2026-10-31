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
    readonly property Component selectedPreset: Settings.defaultPreset === "test"
        ? testPreset : clockPreset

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
            contentComponent: root.selectedPreset
        }
    }

    Component {
        id: notchStyle
        Styles.Notch {
            contentComponent: root.selectedPreset
        }
    }

    Component {
        id: topBarStyle
        Styles.TopBar {
            contentComponent: root.selectedPreset
        }
    }

    Component {
        id: testPreset

        Presets.Test {}
    }

    Component {
        id: clockPreset

        Presets.Clock {}
    }
}
