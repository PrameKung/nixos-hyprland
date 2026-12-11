pragma Singleton

import QtQuick
import "../../theme"

QtObject {
    // Figma 115:164 and 115:218.
    readonly property int panelWidth: 720
    readonly property int panelHeight: 193
    readonly property int gap: 12
    readonly property int searchPadding: 6
    readonly property int thumbnailHeight: 96
    readonly property real thumbnailWidth: thumbnailHeight * 16 / 9
    readonly property int thumbnailRadius: 18
    readonly property int footerHeight: 15
    readonly property int neighborsPerSide: 2
    readonly property int sideInset: Geometry.pillBorderWidth
    readonly property int textInset: Geometry.pillExpandedContentInset - sideInset
}
