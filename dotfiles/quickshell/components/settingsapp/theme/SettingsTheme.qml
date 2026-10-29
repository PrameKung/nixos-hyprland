pragma Singleton

import QtQuick

// SystemPalette follows the active desktop/GTK colors supplied through Qt's
// platform integration, including a dark theme when the system uses one.
SystemPalette {
    colorGroup: SystemPalette.Active

    readonly property color surface: base
    readonly property color sidebar: button
    readonly property color sidebarBackground: Qt.darker(sidebar, 1.04)
    readonly property color section: alternateBase
    readonly property color input: base
    readonly property color border: midlight
    readonly property color secondaryText: placeholderText
    readonly property color primary: highlight
    readonly property color primaryText: highlightedText
    readonly property color navigationSelection: Qt.rgba(
        text.r, text.g, text.b, 0.12)
    readonly property color navigationHover: Qt.rgba(
        text.r, text.g, text.b, 0.07)
    readonly property color control: button
    readonly property color controlText: buttonText
    readonly property color disabled: mid
}
