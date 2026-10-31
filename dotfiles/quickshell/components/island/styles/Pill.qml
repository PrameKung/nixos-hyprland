pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../theme"

PanelWindow {
    id: root
    WlrLayershell.namespace: "island"

    // The caller supplies the screen and preset; this style owns the surface.
    property Component contentComponent
    property int compactWidth: Geometry.pillCompactWidth
    readonly property QtObject presetItem: contentLoader.item

    implicitWidth: presetItem && presetItem.preferredSurfaceSize.width > 0
        ? presetItem.preferredSurfaceSize.width : compactWidth
    implicitHeight: presetItem && presetItem.preferredSurfaceSize.height > 0
        ? presetItem.preferredSurfaceSize.height : Geometry.pillCompactHeight
    color: "transparent"
    anchors.top: true
    margins.top: Geometry.pillTopMargin
    exclusiveZone: Geometry.pillCompactHeight
    focusable: false

    mask: Region {
        item: surface
        radius: Geometry.pillCompactRadius
    }

    Rectangle {
        id: surface
        anchors.fill: parent
        color: Colors.islandBg
        border.color: Colors.islandBorder
        border.width: Geometry.pillBorderWidth
        radius: Geometry.pillCompactRadius

        Loader {
            id: contentLoader
            anchors.fill: parent
            anchors.margins: Geometry.pillCompactContentInset
            sourceComponent: root.contentComponent
            clip: true
        }
    }
}
