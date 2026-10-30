pragma Singleton

import QtQuick

QtObject {
    // Logical pixels. Pill presentation only; not notch or top-bar geometry.
    // Figma 1:6: all five base compact variants.
    readonly property int pillCompactWidth: 140
    readonly property int pillCompactHeight: 36
    readonly property int pillCompactRadius: 18
    readonly property int pillCompactPadding: 6
    readonly property int pillBorderWidth: 1
    readonly property int pillIconSize: 20
    readonly property int pillIconOnlySize: 36

    // Figma padding excludes the inset outline; consumers add it once.
    readonly property int pillCompactContentInset: pillCompactPadding + pillBorderWidth

    // Figma 14:138: center the whole single- or two-Island group.
    // Zone width describes layout, not a transparent window's input region.
    readonly property int pillZoneWidth: 640
    readonly property int pillGroupGap: 8

    // Figma monitor previews 1:2 and 1:3.
    readonly property int pillTopMargin: 8
}
