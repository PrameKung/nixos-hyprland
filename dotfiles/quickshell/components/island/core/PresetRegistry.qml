import QtQml

QtObject {
    readonly property url fallbackSource: Qt.resolvedUrl("../presets/ClockPreset.qml")
    readonly property var presetSources: ({
        clock: fallbackSource,
        // clock: Qt.resolvedUrl("../presets/IndexPreset.qml"),
        index: Qt.resolvedUrl("../presets/IndexPreset.qml"),
        workspace: Qt.resolvedUrl("../presets/WorkspacePreset.qml"),
        notification: Qt.resolvedUrl("../presets/NotificationPreset.qml"),
        volume: Qt.resolvedUrl("../presets/VolumePreset.qml"),
        brightness: Qt.resolvedUrl("../presets/BrightnessPreset.qml"),
        battery: Qt.resolvedUrl("../presets/BatteryPreset.qml")
    })

    function hasPreset(presetId) {
        return typeof presetId === "string"
            && Object.prototype.hasOwnProperty.call(presetSources, presetId);
    }

    function sourceFor(presetId) {
        return hasPreset(presetId)
            ? presetSources[presetId]
            : fallbackSource;
    }
}
