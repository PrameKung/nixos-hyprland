pragma Singleton

import QtQuick

QtObject {
    // Logical pixels. Pill measurements come from Figma.
    // Figma 1:6: all five base compact variants.
    readonly property int pillCompactWidth: 140
    readonly property int pillCompactHeight: 36
    readonly property int pillCompactRadius: 18
    readonly property int pillCompactPadding: 6
    readonly property int pillBorderWidth: 1
    readonly property int presetIconSize: 20
    readonly property int pillIconSize: presetIconSize
    readonly property int pillIconOnlySize: 36

    // Figma padding excludes the inset outline; consumers add it once.
    readonly property int pillCompactContentInset: pillCompactPadding + pillBorderWidth
    // Expanded panel reference: 27:1268.
    readonly property int pillExpandedRadius: 24
    readonly property int pillExpandedPadding: 12
    readonly property int pillExpandedContentInset: pillExpandedPadding + pillBorderWidth
    readonly property int notificationImageSize: 48
    readonly property int notificationImageRadius: 12
    readonly property int notificationContentHeight: 57
    readonly property int notificationGap: 12
    readonly property int notificationTextGap: 6
    readonly property int notificationBodyHeight: 34
    readonly property int notificationButtonHeight: 27
    readonly property int notificationButtonRadius: 12
    readonly property int notificationButtonHorizontalPadding: 18

    // Figma 14:138: center the whole single- or two-Island group.
    // Zone width describes layout, not a transparent window's input region.
    readonly property int pillZoneWidth: 640
    readonly property int pillGroupGap: 8

    // Figma monitor previews 1:2 and 1:3.
    readonly property int pillTopMargin: 8

    // User-approved concepts; these styles have no Figma reference.
    readonly property int notchCompactWidth: 140
    readonly property int notchHeight: 36
    readonly property int notchBottomRadius: 18
    readonly property int notchTopCurveRadius: 18
    readonly property int notchBorderWidth: 1
    readonly property int notchContentInset: 7
    readonly property int topBarHeight: 36
    readonly property int topBarNormalContentWidth: 140
    readonly property int topBarDividerWidth: 1
    readonly property int topBarContentInset: 7

    // Diagnostic state sizes, using documented compact/notification dimensions.
    readonly property int testCompactWidth: 36
    readonly property int testNormalWidth: 140
    readonly property int testExpandedWidth: 360
    readonly property int testCollapsedHeight: 36
    readonly property int testExpandedHeight: 122
}
