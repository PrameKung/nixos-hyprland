import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire

PopupWindow {
    id: root

    required property var anchorItem

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property real sinkVolume: sink?.audio?.volume ?? 0
    readonly property real sourceVolume: source?.audio?.volume ?? 0

    function setVolume(node, volume) {
        if (node?.audio)
            node.audio.volume = Math.max(0, Math.min(1.5, volume));
    }

    function deviceName(node, fallback) {
        if (!node)
            return fallback;

        return node.description || node.nickname || node.name || fallback;
    }

    visible: false
    implicitWidth: 360
    implicitHeight: 420
    color: "transparent"
    grabFocus: true

    anchor.item: anchorItem
    anchor.edges: Edges.Bottom | Edges.Right
    anchor.gravity: Edges.Bottom | Edges.Right
    anchor.adjustment: PopupAdjustment.Slide
    anchor.margins.top: 6

    PwObjectTracker {
        objects: Pipewire.nodes.values
    }

    Rectangle {
        anchors.fill: parent
        radius: 12
        color: "#15181d"
        border.width: 1
        border.color: "#303640"

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 12

            Text {
                text: "Audio"
                color: "#e6e9ef"
                font.family: "Noto Sans"
                font.pixelSize: 15
                font.weight: Font.DemiBold
            }

            Text {
                text: "Output"
                color: "#8b919b"
                font.family: "Noto Sans"
                font.pixelSize: 10
                font.weight: Font.DemiBold
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Rectangle {
                    width: 58
                    height: 28
                    radius: 8
                    color: outputMuteMouse.containsMouse ? "#303640" : "#20242b"

                    Text {
                        anchors.centerIn: parent
                        text: root.sink?.audio?.muted ? "Muted" : "Mute"
                        color: root.sink?.audio?.muted ? "#f38ba8" : "#e6e9ef"
                        font.family: "Noto Sans"
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                    }

                    MouseArea {
                        id: outputMuteMouse

                        anchors.fill: parent
                        enabled: root.sink?.audio !== null && root.sink?.audio !== undefined
                        hoverEnabled: true
                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: root.sink.audio.muted = !root.sink.audio.muted
                    }
                }

                VolumeSlider {
                    id: outputSlider

                    Layout.fillWidth: true
                    value: root.sinkVolume
                    enabled: root.sink?.audio !== null && root.sink?.audio !== undefined
                    onValueRequested: value => root.setVolume(root.sink, value)
                }

                Text {
                    Layout.preferredWidth: 38
                    horizontalAlignment: Text.AlignRight
                    text: Math.round(root.sinkVolume * 100) + "%"
                    color: "#e6e9ef"
                    font.family: "Noto Sans"
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }
            }

            Text {
                Layout.fillWidth: true
                text: root.deviceName(root.sink, "No output device")
                elide: Text.ElideRight
                color: "#a6adc8"
                font.family: "Noto Sans"
                font.pixelSize: 11
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#303640"
            }

            Text {
                text: "Microphone"
                color: "#8b919b"
                font.family: "Noto Sans"
                font.pixelSize: 10
                font.weight: Font.DemiBold
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Rectangle {
                    width: 58
                    height: 28
                    radius: 8
                    color: inputMuteMouse.containsMouse ? "#303640" : "#20242b"

                    Text {
                        anchors.centerIn: parent
                        text: root.source?.audio?.muted ? "Muted" : "Mute"
                        color: root.source?.audio?.muted ? "#f38ba8" : "#e6e9ef"
                        font.family: "Noto Sans"
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                    }

                    MouseArea {
                        id: inputMuteMouse

                        anchors.fill: parent
                        enabled: root.source?.audio !== null && root.source?.audio !== undefined
                        hoverEnabled: true
                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: root.source.audio.muted = !root.source.audio.muted
                    }
                }

                VolumeSlider {
                    id: inputSlider

                    Layout.fillWidth: true
                    value: root.sourceVolume
                    enabled: root.source?.audio !== null && root.source?.audio !== undefined
                    accentColor: "#a6e3a1"
                    onValueRequested: value => root.setVolume(root.source, value)
                }

                Text {
                    Layout.preferredWidth: 38
                    horizontalAlignment: Text.AlignRight
                    text: Math.round(root.sourceVolume * 100) + "%"
                    color: "#e6e9ef"
                    font.family: "Noto Sans"
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }
            }

            Text {
                Layout.fillWidth: true
                text: root.deviceName(root.source, "No microphone")
                elide: Text.ElideRight
                color: "#a6adc8"
                font.family: "Noto Sans"
                font.pixelSize: 11
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#303640"
            }

            Text {
                text: "Output devices"
                color: "#8b919b"
                font.family: "Noto Sans"
                font.pixelSize: 10
                font.weight: Font.DemiBold
            }

            Flickable {
                id: outputDeviceFlickable

                Layout.fillWidth: true
                Layout.fillHeight: true
                contentWidth: width
                contentHeight: outputDeviceList.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: outputDeviceList

                    width: outputDeviceFlickable.width
                    spacing: 6

                    Repeater {
                        model: Pipewire.nodes

                        delegate: Rectangle {
                            id: outputDevice

                            required property var modelData

                            readonly property bool isOutput: modelData.isSink && !modelData.isStream
                            readonly property bool selected: modelData === root.sink

                            visible: isOutput
                            width: outputDeviceList.width
                            height: visible ? 38 : 0
                            radius: 8
                            color: outputDeviceMouse.containsMouse ? "#303640"
                                 : selected ? "#252f3d"
                                 : "#20242b"

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                spacing: 8

                                Rectangle {
                                    width: 7
                                    height: 7
                                    radius: 4
                                    color: outputDevice.selected ? "#8ab4f8" : "#737985"
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: root.deviceName(outputDevice.modelData, "Unknown output")
                                    elide: Text.ElideRight
                                    color: "#e6e9ef"
                                    font.family: "Noto Sans"
                                    font.pixelSize: 11
                                    font.weight: outputDevice.selected ? Font.DemiBold : Font.Medium
                                }

                                Text {
                                    visible: outputDevice.selected
                                    text: "Default"
                                    color: "#8ab4f8"
                                    font.family: "Noto Sans"
                                    font.pixelSize: 10
                                }
                            }

                            MouseArea {
                                id: outputDeviceMouse

                                anchors.fill: parent
                                enabled: outputDevice.isOutput
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Pipewire.preferredDefaultAudioSink = outputDevice.modelData
                            }
                        }
                    }
                }
            }
        }
    }
}
