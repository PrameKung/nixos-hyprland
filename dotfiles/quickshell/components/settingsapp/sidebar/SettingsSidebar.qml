import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../theme" as Theme

Rectangle {
    id: root

    required property var tabs
    required property string currentTabId
    property bool compact: false

    signal tabSelected(string tabId)

    color: Theme.SettingsTheme.sidebarBackground
    border.width: 0

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 0
        spacing: 0

        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            contentWidth: availableWidth

            ColumnLayout {
                x: 16
                y: 16
                width: Math.max(0, parent.width - 32)
                spacing: 12

                Repeater {
                    model: root.tabs

                    delegate: SettingsSidebarItem {
                        required property var modelData

                        Layout.fillWidth: true
                        tabId: modelData.id
                        title: modelData.title
                        subtitle: typeof modelData.subtitle === "string"
                            ? modelData.subtitle : ""
                        iconName: modelData.iconName
                        compact: root.compact
                        selected: root.currentTabId === tabId
                        onActivated: tabId => root.tabSelected(tabId)
                    }
                }

                Item {
                    Layout.preferredHeight: 16
                }
            }
        }
    }
}
