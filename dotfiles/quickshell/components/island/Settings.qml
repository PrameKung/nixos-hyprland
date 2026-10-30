pragma Singleton

import QtQuick

QtObject {
    // In-memory preferences; persistence can be added with the settings app.
    readonly property var presentationStyles: ["pill", "notch", "topbar"]
    readonly property var defaultPresets: ["clock"]

    property string presentationStyle: "pill"
    property string defaultPreset: "clock"

    onPresentationStyleChanged: {
        if (!presentationStyles.includes(presentationStyle))
            presentationStyle = "pill";
    }

    onDefaultPresetChanged: {
        if (!defaultPresets.includes(defaultPreset))
            defaultPreset = "clock";
    }
}
