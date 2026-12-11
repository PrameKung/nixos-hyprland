pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Window
import Quickshell
import Quickshell.Hyprland
import "."
import "presets" as Presets
import "styles" as Styles
import "services" as Services
import "components/search" as Search

Scope {
    id: root

    readonly property var styleComponents: ({
        pill: pillStyle,
        notch: notchStyle,
        topbar: topBarStyle
    })
    readonly property var presetComponents: ({
        clock: clockPreset,
        notification: notificationPreset,
        workspace: workspacePreset,
        power: powerPreset,
        sound: soundPreset,
        brightness: brightnessPreset,
        wallpaper: wallpaperPreset
    })
    readonly property Component selectedPreset: presetComponents[Services.IslandController.currentPreset] ?? null

    Variants {
        model: Quickshell.screens

        Loader {
            id: styleLoader
            required property var modelData

            sourceComponent: root.styleComponents[Settings.presentationStyle]

            Search.SearchContentCache {
                id: searchCache
                // Keep hidden scene-graph resources in this window between opens.
                parent: styleLoader.item ? styleLoader.item.contentItem : styleLoader
                keyboardFocusEnabled: styleLoader.modelData.name === Quickshell.screens[0]?.name
            }

            Search.SearchContentCache {
                id: clipboardCache
                clipboard: true
                parent: searchCache.parent
                keyboardFocusEnabled: searchCache.keyboardFocusEnabled
            }

            Component {
                id: clipboardPreset
                Presets.AppSearch { contentCache: clipboardCache }
            }

            Component {
                id: appSearchPreset
                Presets.AppSearch { contentCache: searchCache }
            }

            Binding {
                target: styleLoader.item
                property: "contentComponent"
                value: Services.IslandController.currentPreset === "appsearch"
                    ? appSearchPreset : Services.IslandController.currentPreset === "clipboard"
                    ? clipboardPreset : root.selectedPreset
                when: styleLoader.status === Loader.Ready
            }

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

            // Hyprland clears this popup grab on an outside click.
            HyprlandFocusGrab {
                windows: styleLoader.item ? [styleLoader.item] : []
                active: styleLoader.item !== null && styleLoader.item.presetItem !== null
                    && styleLoader.item.presetItem.dismissOnOutsideClick
                    && styleLoader.modelData.name === Quickshell.screens[0]?.name
                onCleared: {
                    if (styleLoader.item && styleLoader.item.presetItem
                        && styleLoader.item.presetItem.dismissOnOutsideClick)
                        styleLoader.item.presetItem.outsideClicked();
                }
            }

            Connections {
                // A compositor keybinding can move keyboard focus without
                // clearing the pointer grab (for example, launching an app).
                target: styleLoader.item ? styleLoader.item.contentItem.Window.window : null
                function onActiveChanged() {
                    if (!target.active && styleLoader.item && styleLoader.item.presetItem
                        && styleLoader.item.presetItem.wantsKeyboardFocus
                        && styleLoader.modelData.name === Quickshell.screens[0]?.name)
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
        Styles.Pill {}
    }

    Component {
        id: notchStyle
        Styles.Notch {}
    }

    Component {
        id: topBarStyle
        Styles.TopBar {}
    }

    Component {
        id: notificationPreset

        Presets.Notification {}
    }

    Component {
        id: workspacePreset

        Presets.Workspace {}
    }

    Component {
        id: powerPreset
        Presets.Power {}
    }

    Component {
        id: clockPreset

        Presets.Clock {}
    }

    Component {
        id: soundPreset

        Presets.Sound {}
    }

    Component {
        id: wallpaperPreset

        Presets.Wallpaper {}
    }

    Component {
        id: brightnessPreset

        Presets.Brightness {}
    }
}
