pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../theme"

PanelWindow {
    id: root
    WlrLayershell.namespace: "island"

    property Component contentComponent
    readonly property QtObject presetItem: contentLoader.item

    implicitHeight: Geometry.topBarHeight
    anchors {
        top: true
        left: true
        right: true
    }
    exclusiveZone: Geometry.topBarHeight
    focusable: false
    color: Colors.islandBg

    Binding {
        target: root.presetItem
        property: "expandedEnabled"
        value: false
        when: root.presetItem !== null
    }

    Item {
        id: contentArea
        anchors.centerIn: parent
        width: Math.min(parent.width,
            root.presetItem && root.presetItem.preferredSurfaceSize.width > 0
                ? root.presetItem.preferredSurfaceSize.width
                : Geometry.topBarNormalContentWidth)
        height: parent.height

        Loader {
            id: contentLoader
            anchors.fill: parent
            anchors.margins: Geometry.topBarContentInset
            sourceComponent: root.contentComponent
            clip: true
        }
    }

    Rectangle {
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }
        height: Geometry.topBarDividerWidth
        color: Colors.divider
    }
}
