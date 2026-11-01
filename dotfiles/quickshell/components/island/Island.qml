pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import "."
import "presets" as Presets
import "styles" as Styles
import "services" as Services

Scope {
    id: root

    readonly property var styleComponents: ({
        pill: pillStyle,
        notch: notchStyle,
        topbar: topBarStyle
    })
    readonly property var presetComponents: ({
        clock: clockPreset,
        test: testPreset,
        workspace: workspacePreset,
        power: powerPreset,
        appsearch: appSearchPreset
    })
    readonly property Component selectedPreset: presetComponents[Services.IslandController.currentPreset]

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

            Binding {
                target: styleLoader.item ? styleLoader.item.presetItem : null
                property: "targetScreen"
                value: styleLoader.modelData
                when: styleLoader.item !== null && styleLoader.item.presetItem !== null
            }

            Binding {
                target: styleLoader.item ? styleLoader.item.presetItem : null
                property: "requestedState"
                value: Services.IslandController.currentState
                when: styleLoader.item !== null && styleLoader.item.presetItem !== null
            }

            // Hyprland clears this popup grab on an outside click. Release
            // the keyboard by dismissing the preset rather than holding an
            // exclusive layer-shell keyboard focus over the clicked app.
            HyprlandFocusGrab {
                windows: styleLoader.item ? [styleLoader.item] : []
                active: styleLoader.item !== null && styleLoader.item.presetItem !== null
                    && styleLoader.item.presetItem.wantsKeyboardFocus
                    && styleLoader.modelData.name === Quickshell.screens[0]?.name
                onCleared: {
                    if (styleLoader.item && styleLoader.item.presetItem
                        && styleLoader.item.presetItem.wantsKeyboardFocus)
                        styleLoader.item.presetItem.dismissRequested();
                }
            }

            Connections {
                target: styleLoader.item ? styleLoader.item.presetItem : null
                function onStateRequested(targetState) {
                    Services.IslandController.setState(targetState);
                }
                function onDismissRequested() {
                    Services.IslandController.dismiss();
                }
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
        id: workspacePreset

        Presets.Workspace {}
    }

    Component {
        id: appSearchPreset
        Presets.AppSearch {}
    }

    Component {
        id: powerPreset
        Presets.Power {}
    }

    Component {
        id: clockPreset

        Presets.Clock {}
    }
}
