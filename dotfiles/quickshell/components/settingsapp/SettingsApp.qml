pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../settings" as AppSettings
import "animations" as SettingsAnimations
import "pages" as SettingsPages
import "sidebar" as SettingsSidebar
import "theme" as Theme
import "types" as SettingsTypes

Scope {
    id: root

    readonly property int pageContentMaxWidth: 840

    SettingsTypes.SettingsNavigation {
        id: navigation
    }

    SettingsTypes.IslandSettingsState {
        id: islandState
    }

    function changed(): void {
        saveTimer.restart();
    }

    function notifySaveFailure(message): void {
        console.warn(`Settings: ${message}`);
        notificationProcess.exec([
            "notify-send",
            "--app-name=minimal-hyprland",
            "Settings",
            message
        ]);
    }

    function open(): void {
        islandState.load(AppSettings.Settings.data);
        window.visible = false;
        Qt.callLater(() => window.visible = true);
    }

    IpcHandler {
        target: "settings"
        function open(): void { root.open(); }
        function close(): void { window.visible = false; }
        function toggle(): void { window.visible ? window.visible = false : root.open(); }
    }

    Connections {
        target: AppSettings.Settings
        function onSaveSucceeded(): void { islandState.load(AppSettings.Settings.data); }
        function onSaveFailed(message): void { root.notifySaveFailure(message); }
    }

    Timer {
        id: saveTimer

        // Combine a slider drag into one write while keeping the running shell
        // effectively in sync with the setting the user just changed.
        interval: 120
        onTriggered: AppSettings.Settings.save(islandState.toData())
    }

    property Process notificationProcess: Process {
    }

    FloatingWindow {
        id: window

        title: "Settings"
        implicitWidth: 960
        implicitHeight: 700
        visible: false
        color: Theme.SettingsTheme.window

        // Preserve access to every page on narrow windows without letting the
        // sidebar consume most of the available space.
        readonly property bool sidebarCompact: width < 840

        Rectangle {
            anchors.fill: parent
            color: Theme.SettingsTheme.window

            RowLayout {
                anchors.fill: parent
                spacing: 0

                SettingsSidebar.SettingsSidebar {
                    Layout.fillHeight: true
                    Layout.preferredWidth: window.sidebarCompact ? 76 : 238

                    Behavior on Layout.preferredWidth {
                        SettingsAnimations.PresetTransition {
                        }
                    }

                    tabs: navigation.tabs
                    currentTabId: navigation.currentTabId
                    compact: window.sidebarCompact
                    onTabSelected: tabId => navigation.currentTabId = tabId
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.margins: 24
                    spacing: 14

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.maximumWidth: root.pageContentMaxWidth
                        Layout.alignment: Qt.AlignHCenter
                        Text {
                            Layout.fillWidth: true
                            text: navigation.currentTab.title
                            color: Theme.SettingsTheme.text
                            font.family: "Noto Sans"
                            font.pixelSize: 28
                            font.weight: Font.DemiBold
                        }
                    }

                    SettingsPages.DynamicIslandPage {
                        visible: navigation.currentTabId === "dynamic-island"
                        contentMaxWidth: root.pageContentMaxWidth
                        state: islandState
                        onChanged: root.changed()
                    }

                    SettingsPages.PlaceholderPage {
                        visible: navigation.currentTabId !== "dynamic-island"
                        contentMaxWidth: root.pageContentMaxWidth
                        title: navigation.currentTab.title
                        description: `${navigation.currentTab.title} settings will appear here.`
                    }
                }
            }
        }
    }
}
