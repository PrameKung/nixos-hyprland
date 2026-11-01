pragma ComponentBehavior: Bound
import QtQuick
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
        { action: "reboot", label: "Reboot", icon: "rotate-cw 1.svg" },
        { action: "poweroff", label: "Power Off", icon: "power 1.svg" }
    ]
    implicitWidth: PowerGeometry.panelWidth - 2 * Geometry.pillExpandedContentInset
    implicitHeight: PowerGeometry.tileSize
    function moveSelection(delta: int): void {
        selectedIndex = selectedIndex < 0 ? (delta > 0 ? 0 : actions.length - 1)
            : (selectedIndex + delta + actions.length) % actions.length;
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

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: PowerGeometry.gap
        Repeater {
            model: root.actions
            Rectangle {
                id: tile
                required property var modelData
                required property int index
                width: PowerGeometry.tileSize
                height: PowerGeometry.tileSize
                radius: PowerGeometry.tileRadius
                // The exact 81:177 render leaves unselected tiles unfilled.
                color: root.selectedIndex === index ? Colors.tileHoverBg : "transparent"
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
                    }
                    Text {
                        width: parent.width
                        text: tile.modelData.label
                        font: Typography.powerLabel
                        color: Colors.textPrimary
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
                    onExited: { if (root.selectedIndex === tile.index) root.selectedIndex = -1; }
                    onClicked: root.activated(tile.modelData.action)
                }
            }
        }
    }
}
