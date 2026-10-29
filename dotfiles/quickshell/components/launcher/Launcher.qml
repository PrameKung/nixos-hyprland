pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

PanelWindow {
    id: root

    property bool opened: false
    readonly property var primaryScreen: Quickshell.screens.find(screen => screen.name === "eDP-2")
        || Quickshell.screens[0]

    function close(): void {
        opened = false;
    }

    function launch(index): void {
        if (index < 0 || index >= applicationModel.values.length)
            return;

        applicationModel.values[index].execute();
        close();
    }

    function searchableText(entry): string {
        return [entry.name, entry.genericName, entry.comment, ...(entry.keywords || [])]
            .join(" ")
            .toLowerCase();
    }

    QtObject {
        id: settingsEntry
        readonly property string name: "Settings"
        readonly property string genericName: "System Settings"
        readonly property string comment: "Configure Dynamic Island and desktop"
        readonly property string icon: "nix-snowflake"
        readonly property var keywords: ["settings", "preferences", "dynamic island", "system"]
        function execute(): void { Quickshell.execDetached(["qs", "ipc", "call", "settings", "open"]); }
    }

    screen: primaryScreen
    visible: opened
    color: "#b30b0d10"
    exclusionMode: ExclusionMode.Ignore
    focusable: true

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            root.opened = !root.opened;
        }

        function open(): void {
            root.opened = true;
        }

        function close(): void {
            root.close();
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.close()
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 100
        width: Math.min(parent.width - 48, 600)
        height: Math.min(parent.height - 160, 510)
        radius: 14
        color: "#15181d"
        border.width: 1
        border.color: "#303640"

        MouseArea {
            anchors.fill: parent
            onClicked: mouse => mouse.accepted = true
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 10

            TextField {
                id: search

                Layout.fillWidth: true
                implicitHeight: 46
                placeholderText: "Search applications"
                color: "#e6e9ef"
                placeholderTextColor: "#737985"
                selectionColor: "#8ab4f8"
                selectedTextColor: "#0b0d10"
                font.family: "Noto Sans"
                font.pixelSize: 14
                leftPadding: 14
                rightPadding: 14
                selectByMouse: true

                background: Rectangle {
                    radius: 10
                    color: "#20242b"
                    border.width: search.activeFocus ? 2 : 1
                    border.color: search.activeFocus ? "#8ab4f8" : "#303640"
                }

                onAccepted: root.launch(applicationList.currentIndex)
                onTextChanged: applicationList.currentIndex = applicationModel.values.length > 0 ? 0 : -1
                Keys.onDownPressed: applicationList.incrementCurrentIndex()
                Keys.onUpPressed: applicationList.decrementCurrentIndex()
                Keys.onEscapePressed: root.close()
            }

            ScriptModel {
                id: applicationModel

                values: {
                    const query = search.text.trim().toLowerCase();
                    const entries = [settingsEntry, ...DesktopEntries.applications.values];
                    const filtered = query.length === 0
                        ? entries
                        : entries.filter(entry => root.searchableText(entry).includes(query));

                    return filtered
                        .sort((left, right) => left.name.localeCompare(right.name))
                        .slice(0, 40);
                }
            }

            ListView {
                id: applicationList

                Layout.fillWidth: true
                Layout.fillHeight: true
                model: applicationModel
                currentIndex: count > 0 ? 0 : -1
                clip: true
                spacing: 4

                delegate: Rectangle {
                    id: applicationDelegate

                    required property var modelData
                    required property int index

                    width: applicationList.width
                    height: 50
                    radius: 9
                    color: ListView.isCurrentItem || applicationMouse.containsMouse
                        ? "#303640"
                        : "transparent"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 12

                        Image {
                            Layout.preferredWidth: 30
                            Layout.preferredHeight: 30
                            source: Quickshell.iconPath(applicationDelegate.modelData.icon, "application-x-executable")
                            sourceSize.width: 30
                            sourceSize.height: 30
                            fillMode: Image.PreserveAspectFit
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1

                            Text {
                                Layout.fillWidth: true
                                text: applicationDelegate.modelData.name
                                color: "#e6e9ef"
                                font.family: "Noto Sans"
                                font.pixelSize: 14
                                font.weight: Font.Medium
                                elide: Text.ElideRight
                            }

                            Text {
                                Layout.fillWidth: true
                                visible: text.length > 0
                                text: applicationDelegate.modelData.genericName
                                color: "#8b919b"
                                font.family: "Noto Sans"
                                font.pixelSize: 11
                                elide: Text.ElideRight
                            }
                        }
                    }

                    MouseArea {
                        id: applicationMouse

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: applicationList.currentIndex = applicationDelegate.index
                        onClicked: root.launch(applicationDelegate.index)
                    }
                }

                Text {
                    anchors.centerIn: parent
                    visible: applicationList.count === 0
                    text: "No applications found"
                    color: "#8b919b"
                    font.family: "Noto Sans"
                    font.pixelSize: 13
                }
            }
        }
    }

    onVisibleChanged: {
        if (visible) {
            search.text = "";
            applicationList.currentIndex = applicationModel.values.length > 0 ? 0 : -1;
            Qt.callLater(() => search.forceActiveFocus());
        }
    }
}
