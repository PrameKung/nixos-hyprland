pragma Singleton

import QtQuick

QtObject {
    readonly property color islandBg: "#000000"
    readonly property color islandBorder: "#272727"
    readonly property color divider: islandBorder

    readonly property color textPrimary: "#FFFFFF"
    readonly property color textMuted: "#737373"
    readonly property color iconPrimary: textPrimary
    readonly property color iconMuted: textMuted

    readonly property color tileBg: "#151515"
    readonly property color tileHoverBg: "#171717"
    readonly property color destructiveAction: "#FF9B9B"
    readonly property color destructiveActionHighlight: "#211212"
    readonly property color volumeMuted: "#DB2626"
    readonly property color sliderTrack: "#262626"
    readonly property color brightness: "#F59E0A"

    // Draw the black overlay above its underlying background, below content.
    readonly property color openAppForeground: "#D97805"
    readonly property color openAppBg: "#451A03"
    readonly property color openAppOverlay: "#000000"
    readonly property real openAppOverlayOpacity: 0.33
    readonly property color neutralButtonBg: "#171717"
    readonly property color neutralButtonOverlay: "#000000"
    readonly property real neutralButtonOverlayOpacity: 0.20

    readonly property color wallpaperOverlay: "#171717"
    readonly property real wallpaperAdjacentOverlayOpacity: 0.60
    readonly property real wallpaperOuterOverlayOpacity: 0.80
}
