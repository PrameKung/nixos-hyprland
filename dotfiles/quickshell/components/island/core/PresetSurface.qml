import QtQuick
import "../animations" as IslandAnimations

Item {
    id: root

    required property var targetScreen
    required property var activeEvent

    readonly property url presetSource: registry.sourceFor(activeEvent?.preset)
    readonly property bool presetOwnsSizeTransition:
        presetLoader.item?.ownsSizeTransition === true
    readonly property bool expanded:
        presetLoader.item?.effectiveExpanded === true
    readonly property real radius: presetLoader.item?.radius ?? implicitHeight / 2

    implicitWidth: presetLoader.item?.implicitWidth ?? 160
    implicitHeight: presetLoader.item?.implicitHeight ?? 36

    Behavior on implicitWidth {
        enabled: !root.presetOwnsSizeTransition
        IslandAnimations.PresetTransition {}
    }

    Behavior on implicitHeight {
        enabled: !root.presetOwnsSizeTransition
        IslandAnimations.PresetTransition {
            damping: 0.75
        }
    }

    PresetRegistry {
        id: registry
    }

    Loader {
        id: presetLoader

        anchors.fill: parent
        source: root.presetSource
    }

    Binding {
        target: presetLoader.item
        property: "targetScreen"
        value: root.targetScreen
        when: presetLoader.item !== null
    }

    Binding {
        target: presetLoader.item
        property: "eventData"
        value: root.activeEvent
        when: presetLoader.item !== null
    }
}
