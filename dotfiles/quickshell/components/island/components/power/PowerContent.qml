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
    function pressAction(event: KeyEvent): void {
        event.accepted = true;
        const action = actions[selectedIndex];
        if (event.isAutoRepeat || !action || keyboardHold.running)
            return;
        if (action.destructive) {
            keyboardHold.key = event.key;
            keyboardHold.start();
        } else {
            activated(action.action);
        }
    }
    onSelectedIndexChanged: keyboardHold.stop()
    onActiveFocusChanged: if (!activeFocus) keyboardHold.stop()
    Keys.onLeftPressed: moveSelection(-1)
    Keys.onRightPressed: moveSelection(1)
    Keys.onTabPressed: moveSelection(1)
    Keys.onBacktabPressed: moveSelection(-1)
    Keys.onEscapePressed: {
        keyboardHold.stop();
        dismissed();
    }
    Keys.onReturnPressed: event => root.pressAction(event)
    Keys.onEnterPressed: event => root.pressAction(event)
    Keys.onSpacePressed: event => root.pressAction(event)
    Keys.onReleased: event => {
        if (!event.isAutoRepeat && event.key === keyboardHold.key)
            keyboardHold.stop();
    }
    Component.onCompleted: Qt.callLater(() => root.forceActiveFocus())

    Timer {
        id: keyboardHold
        property int key: 0
        interval: PowerGeometry.destructiveHoldDuration
        onTriggered: root.activated(root.actions[root.selectedIndex].action)
    }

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
                Canvas {
                    id: holdBorder
                    anchors.fill: parent
                    readonly property bool holding: root.selectedIndex === tile.index
                        && (keyboardHold.running || pointerHold.running)
                    property real animatedProgress: 0
                    readonly property real progress: holding ? animatedProgress : 0
                    visible: progress > 0

                    NumberAnimation on animatedProgress {
                        running: holdBorder.holding
                        from: 0
                        to: 1
                        duration: PowerGeometry.destructiveHoldDuration
                    }
                    onProgressChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.clearRect(0, 0, width, height);
                        if (progress <= 0)
                            return;
                        const inset = PowerGeometry.destructiveHoldStrokeWidth / 2;
                        const right = width - inset;
                        const bottom = height - inset;
                        const radius = PowerGeometry.tileRadius - inset;
                        const perimeter = 2 * (right + bottom - 2 * inset - 4 * radius)
                            + 2 * Math.PI * radius;
                        ctx.beginPath();
                        ctx.moveTo(width / 2, inset);
                        ctx.arcTo(right, inset, right, bottom, radius);
                        ctx.arcTo(right, bottom, inset, bottom, radius);
                        ctx.arcTo(inset, bottom, inset, inset, radius);
                        ctx.arcTo(inset, inset, width / 2, inset, radius);
                        ctx.lineTo(width / 2, inset);
                        ctx.lineWidth = PowerGeometry.destructiveHoldStrokeWidth;
                        ctx.lineCap = "round";
                        ctx.strokeStyle = Colors.destructiveAction;
                        ctx.setLineDash([perimeter * progress, perimeter]);
                        ctx.stroke();
                    }
                }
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
                    id: pointer
                    anchors.fill: parent
                    hoverEnabled: true
                    onPositionChanged: root.selectedIndex = tile.index
                    onEntered: root.selectedIndex = tile.index
                    onPressed: {
                        root.selectedIndex = tile.index;
                        if (tile.modelData.destructive)
                            pointerHold.start();
                    }
                    onReleased: pointerHold.stop()
                    onCanceled: pointerHold.stop()
                    onExited: pointerHold.stop()
                    onClicked: {
                        if (!tile.modelData.destructive)
                            root.activated(tile.modelData.action);
                    }
                    Timer {
                        id: pointerHold
                        interval: PowerGeometry.destructiveHoldDuration
                        onTriggered: {
                            if (pointer.pressed && pointer.containsMouse && root.selectedIndex === tile.index)
                                root.activated(tile.modelData.action);
                        }
                    }
                }
            }
        }
    }
}
