import QtQuick
import "../../settings" as AppSettings

QtObject {
    id: root

    required property bool separated
    required property real mainWidth

    property real compactWidth: 36
    property real gap: 6
    property real progress: separated ? 1 : 0

    readonly property real travel: compactWidth + gap
    readonly property bool running: progressAnimation.running
    readonly property real visibleProgress: Math.max(0, progress)
    readonly property real groupWidth: mainWidth
        + visibleProgress * travel
    readonly property real compactX: mainWidth - compactWidth
        + visibleProgress * travel

    signal contractionFinished

    Behavior on progress {
        PresetTransition {
            id: progressAnimation

            epsilon: root.travel > 0
                ? AppSettings.Settings.dynamicIsland.animation.epsilon / root.travel
                : AppSettings.Settings.dynamicIsland.animation.epsilon
            onRunningChanged: {
                if (!running && !root.separated)
                    root.contractionFinished();
            }
        }
    }
}
