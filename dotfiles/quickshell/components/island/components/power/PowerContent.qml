pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import "../../theme"

FocusScope {
    id: root
    signal activated(string action)
    signal dismissed()
    property int selectedIndex: 0
    readonly property var actions: [
        { action: "lock", label: "Lock", icon: "lock 1.svg" },
        { action: "suspend", label: "Suspend", icon: "moon 1.svg" },
        { action: "logout", label: "Log Out", icon: "square-arrow-right-exit 1.svg" },
        { action: "reboot", label: "Reboot", icon: "rotate-cw 1.svg", destructive: true },
        { action: "poweroff", label: "Power Off", icon: "power 1.svg", destructive: true }
    ]
    implicitWidth: PowerGeometry.panelWidth - 2 * Geometry.pillExpandedContentInset
    implicitHeight: PowerGeometry.tileSize
    function moveSelection(delta: int): void {
        selectedIndex = (selectedIndex + delta + actions.length) % actions.length;
    }
    Keys.onLeftPressed: moveSelection(-1)
    Keys.onRightPressed: moveSelection(1)
    Keys.onTabPressed: moveSelection(1)
    Keys.onBacktabPressed: moveSelection(-1)
    Keys.onEscapePressed: dismissed()
    Keys.onReturnPressed: { if (selectedIndex >= 0) activated(actions[selectedIndex].action); }
    Keys.onEnterPressed: { if (selectedIndex >= 0) activated(actions[selectedIndex].action); }
    Keys.onSpacePressed: { if (selectedIndex >= 0) activated(actions[selectedIndex].action); }
    Component.onCompleted: Qt.callLater(() => root.forceActiveFocus())

    Rectangle {
        x: tiles.x
        width: PowerGeometry.tileSize
        height: PowerGeometry.tileSize
        radius: PowerGeometry.tileRadius
        color: root.actions[root.selectedIndex]?.destructive
            ? Colors.destructiveActionHighlight : Colors.tileHoverBg
        Behavior on color {
            ColorAnimation {
                duration: Geometry.selectionMoveDuration
                easing.type: Easing.OutCubic
            }
        }
        transform: Translate {
            x: root.selectedIndex * (PowerGeometry.tileSize + tiles.spacing)
            Behavior on x {
                NumberAnimation {
                    duration: Geometry.selectionMoveDuration
                    easing.type: Easing.OutCubic
                }
            }
        }
    }

    Row {
        id: tiles
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: PowerGeometry.gap
        Repeater {
            model: root.actions
            Item {
                id: tile
                required property var modelData
                required property int index
                width: PowerGeometry.tileSize
                height: PowerGeometry.tileSize
                Column {
                    anchors.centerIn: parent
                    width: parent.width - 2 * PowerGeometry.tilePadding
                    spacing: PowerGeometry.gap
                    Image {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Geometry.presetIconSize
                        height: Geometry.presetIconSize
                        source: "../../../../assets/icons/" + tile.modelData.icon
                        fillMode: Image.PreserveAspectFit
                        layer.enabled: tile.modelData.destructive === true
                        layer.effect: MultiEffect {
                            colorization: 1
                            colorizationColor: Colors.destructiveAction
                        }
                    }
                    Text {
                        width: parent.width
                        text: tile.modelData.label
                        font: Typography.powerLabel
                        color: tile.modelData.destructive ? Colors.destructiveAction : Colors.textPrimary
                        textFormat: Text.PlainText
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onPositionChanged: root.selectedIndex = tile.index
                    onEntered: root.selectedIndex = tile.index
                    onClicked: root.activated(tile.modelData.action)
                }
            }
        }
    }
}
