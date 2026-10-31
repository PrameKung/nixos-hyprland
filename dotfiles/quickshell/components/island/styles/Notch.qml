pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../theme"

PanelWindow {
    id: root

    property Component contentComponent
    property int compactWidth: Geometry.notchCompactWidth
    readonly property QtObject presetItem: contentLoader.item

    implicitWidth: presetItem && presetItem.preferredSurfaceSize.width > 0
        ? presetItem.preferredSurfaceSize.width : compactWidth
    implicitHeight: presetItem && presetItem.preferredSurfaceSize.height > 0
        ? presetItem.preferredSurfaceSize.height : Geometry.notchHeight
    color: "transparent"
    anchors.top: true
    exclusiveZone: Geometry.notchHeight
    focusable: false

    mask: Region {
        item: surface
        topLeftRadius: 0
        topRightRadius: 0
        bottomLeftRadius: Geometry.notchBottomRadius
        bottomRightRadius: Geometry.notchBottomRadius
    }

    Rectangle {
        id: surface
        anchors.fill: parent
        color: Colors.islandBg
        border.color: Colors.islandBorder
        border.width: Geometry.notchBorderWidth
        topLeftRadius: 0
        topRightRadius: 0
        bottomLeftRadius: Geometry.notchBottomRadius
        bottomRightRadius: Geometry.notchBottomRadius

        Loader {
            id: contentLoader
            anchors.fill: parent
            anchors.margins: Geometry.notchContentInset
            sourceComponent: root.contentComponent
            clip: true
        }
    }
}
