pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../theme"
import "../animations"

PanelWindow {
    id: root
    WlrLayershell.namespace: "island"

    // The caller supplies the screen and preset; this style owns the surface.
    property Component contentComponent
    property int compactWidth: Geometry.pillCompactWidth
    readonly property QtObject presetItem: contentLoader.item
    readonly property bool expanded: presetItem && presetItem.effectiveState === "expanded"

    readonly property real targetWidth: presetItem && presetItem.preferredSurfaceSize.width > 0
        ? presetItem.preferredSurfaceSize.width : compactWidth
    readonly property real targetHeight: presetItem && presetItem.preferredSurfaceSize.height > 0
        ? presetItem.preferredSurfaceSize.height : Geometry.pillCompactHeight
    // Stable transparent backing permits spring overshoot without clipping.
    // The input mask below restricts interaction to the visible surface.
    implicitHeight: screen ? screen.height - Geometry.pillTopMargin : targetHeight
    color: "transparent"
    anchors {
        top: true
        left: true
        right: true
    }
    margins.top: Geometry.pillTopMargin
    exclusiveZone: Geometry.pillCompactHeight
    WlrLayershell.keyboardFocus: presetItem !== null && presetItem.wantsKeyboardFocus
        && (!presetItem.targetScreen || presetItem.targetScreen.name === Quickshell.screens[0]?.name)
            ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    mask: Region {
        item: surface
        radius: surface.radius
    }

    Rectangle {
        id: surface
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        implicitWidth: root.targetWidth
        width: implicitWidth
        implicitHeight: root.targetHeight
        height: implicitHeight
        Behavior on implicitWidth { PresetTransition {} }
        Behavior on implicitHeight { PresetTransition {} }
        color: Colors.islandBg
        border.color: Colors.islandBorder
        border.width: Geometry.pillBorderWidth
        radius: root.expanded ? Geometry.pillExpandedRadius : Geometry.pillCompactRadius

        Loader {
            id: contentLoader
            anchors.fill: parent
            anchors.margins: root.expanded
                ? Geometry.pillExpandedContentInset : Geometry.pillCompactContentInset
            anchors.leftMargin: root.expanded
                ? root.presetItem.expandedSideInset : anchors.margins
            anchors.rightMargin: anchors.leftMargin
            sourceComponent: root.contentComponent
            clip: true
        }
    }
}
