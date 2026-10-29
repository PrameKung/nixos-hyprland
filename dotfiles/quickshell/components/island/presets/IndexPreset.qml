import QtQuick
import QtQuick.Layouts
import Quickshell
import "../templates" as Templates
import "../theme" as Theme

Templates.StandardTemplate {
    id: root

    property var targetScreen: null
    property var eventData: ({})
    readonly property var actionIcons: [
        Qt.resolvedUrl("../../../assets/icons/wifi-high.svg"),
        Qt.resolvedUrl("../../../assets/icons/volume-2.svg"),
        Qt.resolvedUrl("../../../assets/icons/battery.svg")
    ]
    readonly property var actionCommands: [
        ["nmcli", "radio", "wifi", "on"],
        ["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"],
        ["qs", "ipc", "call", "powerMenu", "toggle"]
    ]
    readonly property var payload: eventData?.payload ?? ({})
    readonly property int presetIndex: Number.isFinite(payload.index)
        ? Math.trunc(payload.index)
        : 0

    signal actionTriggered(int index)

    primaryText: `Index ${presetIndex}`
    templateWidth: 140
    expandedWidth: 240
    expandedHeight: 120

    function executeAction(index: int): void {
        const command = actionCommands[index];
        if (!command)
            return;

        Quickshell.execDetached(command);
        actionTriggered(index);
        registerInteraction();
    }

    expandedContent: Component {
        GridLayout {
            anchors.fill: parent
            anchors.margins: 12
            columns: 3
            rows: 3
            rowSpacing: 8
            columnSpacing: 8

            Rectangle {
                Layout.row: 0
                Layout.column: 0
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.columnSpan: 1
                radius: 12
                color: Theme.Colors.transparent
                border.width: 1
                border.color: Theme.Colors.border

                Text {
                    anchors.centerIn: parent
                    text: "Preset"
                    color: Theme.Colors.foreground
                    font.family: "Inter"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }
            }

            Rectangle {
                Layout.row: 0
                Layout.column: 1
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.columnSpan: 2
                radius: 12
                color: Theme.Colors.transparent
                border.width: 1
                border.color: Theme.Colors.border

                Text {
                    anchors.centerIn: parent
                    text: `Index ${root.presetIndex}`
                    color: Theme.Colors.foreground
                    font.family: "Inter"
                    font.pixelSize: 14
                    font.weight: Font.Bold
                }
            }

            Repeater {
                model: root.actionIcons

                delegate: Rectangle {
                    required property int index
                    required property url modelData

                    Layout.row: 2
                    Layout.column: index
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 12
                    color: Theme.Colors.transparent
                    border.width: 1
                    border.color: Theme.Colors.border

                    Image {
                        anchors.centerIn: parent
                        width: 20
                        height: 20
                        source: modelData
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                    }

                    TapHandler {
                        onPressedChanged: {
                            if (pressed)
                                root.suppressNextToggle = true;
                        }

                        onTapped: {
                            root.executeAction(index);
                            Qt.callLater(() => {
                                root.suppressNextToggle = false;
                            });
                        }
                    }
                }
            }
        }
    }
}
