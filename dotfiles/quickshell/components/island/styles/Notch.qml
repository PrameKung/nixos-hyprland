pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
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
    WlrLayershell.keyboardFocus: presetItem !== null && presetItem.wantsKeyboardFocus
        && (!presetItem.targetScreen || presetItem.targetScreen.name === Quickshell.screens[0]?.name)
            ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    Binding {
        target: root.presetItem
        property: "compactEnabled"
        value: false
        when: root.presetItem !== null
    }

    mask: Region {
        Region {
            item: surface
            bottomLeftRadius: Geometry.notchBottomRadius
            bottomRightRadius: Geometry.notchBottomRadius
        }
        Region {
            x: surface.x - Geometry.notchTopCurveRadius
            width: Geometry.notchTopCurveRadius
            height: Geometry.notchTopCurveRadius
            Region {
                x: -Geometry.notchTopCurveRadius
                width: 2 * Geometry.notchTopCurveRadius
                height: 2 * Geometry.notchTopCurveRadius
                shape: RegionShape.Ellipse
                intersection: Intersection.Subtract
            }
        }
        Region {
            x: surface.x + surface.width
            width: Geometry.notchTopCurveRadius
            height: Geometry.notchTopCurveRadius
            Region {
                width: 2 * Geometry.notchTopCurveRadius
                height: 2 * Geometry.notchTopCurveRadius
                shape: RegionShape.Ellipse
                intersection: Intersection.Subtract
            }
        }
    }

    Item {
        id: surface
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        implicitWidth: root.targetWidth
        width: implicitWidth
        implicitHeight: root.targetHeight
        height: implicitHeight
        Behavior on implicitWidth { PresetTransition {} }
        Behavior on implicitHeight { PresetTransition {} }

        Shape {
            id: outline
            x: -Geometry.notchTopCurveRadius
            width: surface.width + 2 * Geometry.notchTopCurveRadius
            height: surface.height
            readonly property real curve: Geometry.notchTopCurveRadius
            readonly property real bottomRadius: Math.min(Geometry.notchBottomRadius,
                surface.width / 2, Math.max(0, height - curve))

            ShapePath {
                fillColor: Colors.islandBg
                strokeColor: Colors.islandBorder
                strokeWidth: Geometry.notchBorderWidth
                // Start at the right edge and finish at the left edge so the
                // fill closes across the screen edge without stroking it.
                startX: outline.width
                startY: 0
                PathArc {
                    x: outline.width - outline.curve; y: outline.curve
                    radiusX: outline.curve; radiusY: outline.curve
                    direction: PathArc.Counterclockwise
                }
                PathLine { x: outline.width - outline.curve; y: outline.height - outline.bottomRadius }
                PathArc {
                    x: outline.width - outline.curve - outline.bottomRadius; y: outline.height
                    radiusX: outline.bottomRadius; radiusY: outline.bottomRadius
                }
                PathLine { x: outline.curve + outline.bottomRadius; y: outline.height }
                PathArc {
                    x: outline.curve; y: outline.height - outline.bottomRadius
                    radiusX: outline.bottomRadius; radiusY: outline.bottomRadius
                }
                PathLine { x: outline.curve; y: outline.curve }
                PathArc {
                    x: 0; y: 0
                    radiusX: outline.curve; radiusY: outline.curve
                    direction: PathArc.Counterclockwise
                }
            }
        }

        Loader {
            id: contentLoader
            anchors.fill: parent
            anchors.margins: root.presetItem && root.presetItem.effectiveState === "expanded"
                ? Geometry.pillExpandedContentInset : Geometry.notchContentInset
            anchors.leftMargin: root.presetItem && root.presetItem.effectiveState === "expanded"
                ? root.presetItem.expandedSideInset : anchors.margins
            anchors.rightMargin: anchors.leftMargin
            sourceComponent: root.contentComponent
            clip: true
        }
    }
}
