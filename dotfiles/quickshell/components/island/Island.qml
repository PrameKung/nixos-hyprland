pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "animations" as IslandAnimations
import "core" as IslandCore
import "../settings" as AppSettings
import "theme" as Theme

PanelWindow {
    id: root

    required property var notificationSource
    required property var brightnessSource
    property real compactGap: AppSettings.Settings.dynamicIsland.appearance.compactGap

    readonly property real compactWidth: 36
    readonly property real maximumIslandHeight: 120
    readonly property real islandTopMargin:
        AppSettings.Settings.dynamicIsland.appearance.topMargin

    implicitHeight: islandTopMargin + maximumIslandHeight
    exclusiveZone: 44
    focusable: false
    aboveWindows: true
    color: Theme.Colors.transparent

    mask: Region {
        Region {
            item: islandSurface
            radius: islandSurface.radius
        }

        Region {
            item: compactSurface
            radius: compactSurface.radius
        }
    }

    anchors {
        top: true
        left: true
        right: true
    }

    margins {
        left: 8
        right: 8
    }

    IslandCore.ActivityHub {
        screen: root.screen
        notificationSource: root.notificationSource
        brightnessSource: root.brightnessSource
        onEventTriggered: eventData => {
            if (!islandSurface.expanded)
                presetController.enqueue(eventData);
        }
        onEventCancelled: dedupeKey => presetController.remove(dedupeKey)
    }

    IslandCore.PresetController {
        id: presetController

        defaultPreset: AppSettings.Settings.dynamicIsland.defaultPreset
    }

    IslandAnimations.CompactMorph {
        id: compactMorph

        separated: compactSurface.targetHasIcon
        mainWidth: islandSurface.width
        compactWidth: root.compactWidth
        gap: root.compactGap
        onContractionFinished: compactSurface.finishContraction()
    }

    Item {
        id: islandGroup

        implicitWidth: compactMorph.groupWidth
        implicitHeight: Math.max(islandSurface.height, compactSurface.height)

        anchors {
            top: parent.top
            topMargin: root.islandTopMargin
            horizontalCenter: parent.horizontalCenter
        }

        IslandCore.PresetSurface {
            id: islandSurface

            x: 0
            y: 0
            z: 1
            width: implicitWidth
            height: implicitHeight
            targetScreen: root.screen
            activeEvent: presetController.primaryEvent
        }

        IslandCore.CompactPresetSurface {
            id: compactSurface

            x: compactMorph.compactX
            y: 0
            z: 0
            width: root.compactWidth
            height: implicitHeight
            targetScreen: root.screen
            activeEvent: presetController.secondaryEvent
        }
    }
}
