pragma Singleton

import QtQuick

QtObject {
    // Compact body preview starts 7 px after the image in Figma 14:534.
    readonly property int previewTextInset: 7

    // Expanded content measurements from Figma 27:1268.
    readonly property int imageSize: 48
    readonly property int imageRadius: 12
    readonly property int contentHeight: 57
    readonly property int gap: 12
    readonly property int textGap: 6
    readonly property int bodyHeight: 34
    readonly property int buttonHeight: 27
    readonly property int buttonRadius: 12
    readonly property int buttonHorizontalPadding: 18
}
