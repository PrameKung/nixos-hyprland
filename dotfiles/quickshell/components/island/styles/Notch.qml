pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../theme"
import "../animations"

PanelWindow {
    id: root
    WlrLayershell.namespace: "island"

    property Component contentComponent
    property int compactWidth: Geometry.notchCompactWidth
    readonly property QtObject presetItem: contentLoader.item

    readonly property real targetWidth: presetItem && presetItem.preferredSurfaceSize.width > 0
        ? presetItem.preferredSurfaceSize.width : compactWidth
    readonly property real targetHeight: presetItem && presetItem.preferredSurfaceSize.height > 0
        ? presetItem.preferredSurfaceSize.height : Geometry.notchHeight
    // Keep the backing window stable; only the masked surface receives input.
    implicitHeight: screen ? screen.height : targetHeight
    color: "transparent"
    anchors {
        top: true
        left: true
        right: true
    }
    exclusiveZone: Geometry.notchHeight
    focusable: false

    Binding {
        target: root.presetItem
        property: "compactEnabled"
        value: false
        when: root.presetItem !== null
    }

    mask: Region {
        item: surface
        topLeftRadius: 0
        topRightRadius: 0
        bottomLeftRadius: Geometry.notchBottomRadius
        bottomRightRadius: Geometry.notchBottomRadius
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
