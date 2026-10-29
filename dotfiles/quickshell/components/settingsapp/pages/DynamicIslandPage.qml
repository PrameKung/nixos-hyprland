import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../../settings" as AppSettings
import "../controls" as SettingsControls

ScrollView {
    id: root

    required property var state
    required property int contentMaxWidth

    signal changed

    Layout.fillWidth: true
    Layout.fillHeight: true
    clip: true
    contentWidth: availableWidth

    ColumnLayout {
        x: Math.max(0, (parent.width - width) / 2)
        width: Math.min(parent.width, root.contentMaxWidth)
        spacing: 12

        SettingsControls.SettingsSection {
            Layout.fillWidth: true
            title: "General"
            SettingsControls.SettingsToggle {
                Layout.fillWidth: true
                title: "Enable Dynamic Island"
                detail: "Show the island on connected displays"
                checked: root.state.enabled
                onToggled: value => {
                    root.state.enabled = value;
                    root.changed();
                }
            }
        }

        SettingsControls.SettingsSection {
            Layout.fillWidth: true
            title: "Activities"
            SettingsControls.SettingsToggle { Layout.fillWidth: true; title: "Workspace"; checked: root.state.workspaceEnabled; onToggled: value => { root.state.workspaceEnabled = value; root.changed(); } }
            SettingsControls.SettingsSlider { Layout.fillWidth: true; title: "Workspace display time"; suffix: " ms"; from: 100; to: 5000; stepSize: 100; value: root.state.workspaceDuration; onValueEdited: value => { root.state.workspaceDuration = value; root.changed(); } }
            SettingsControls.SettingsToggle { Layout.fillWidth: true; title: "Volume"; checked: root.state.volumeEnabled; onToggled: value => { root.state.volumeEnabled = value; root.changed(); } }
            SettingsControls.SettingsSlider { Layout.fillWidth: true; title: "Volume display time"; suffix: " ms"; from: 100; to: 5000; stepSize: 100; value: root.state.volumeDuration; onValueEdited: value => { root.state.volumeDuration = value; root.changed(); } }
            SettingsControls.SettingsToggle { Layout.fillWidth: true; title: "Brightness"; checked: root.state.brightnessEnabled; onToggled: value => { root.state.brightnessEnabled = value; root.changed(); } }
            SettingsControls.SettingsSlider { Layout.fillWidth: true; title: "Brightness display time"; suffix: " ms"; from: 100; to: 5000; stepSize: 100; value: root.state.brightnessDuration; onValueEdited: value => { root.state.brightnessDuration = value; root.changed(); } }
            SettingsControls.SettingsToggle { Layout.fillWidth: true; title: "Notification"; checked: root.state.notificationEnabled; onToggled: value => { root.state.notificationEnabled = value; root.changed(); } }
            SettingsControls.SettingsSlider { Layout.fillWidth: true; title: "Notification display duration"; suffix: " ms"; from: 500; to: 10000; stepSize: 100; value: root.state.notificationDuration; onValueEdited: value => { root.state.notificationDuration = value; root.changed(); } }
            SettingsControls.SettingsToggle { Layout.fillWidth: true; title: "Battery and charging"; checked: root.state.batteryEnabled; onToggled: value => { root.state.batteryEnabled = value; root.changed(); } }
            SettingsControls.SettingsToggle { Layout.fillWidth: true; title: "Compact battery beside clock"; checked: root.state.compactBattery; onToggled: value => { root.state.compactBattery = value; root.changed(); } }
            SettingsControls.SettingsSlider { Layout.fillWidth: true; title: "Battery display time"; suffix: " ms"; from: 500; to: 10000; stepSize: 100; value: root.state.batteryDuration; onValueEdited: value => { root.state.batteryDuration = value; root.changed(); } }
        }

        SettingsControls.SettingsButton {
            Layout.alignment: Qt.AlignRight
            text: "Reset to defaults"
            onClicked: AppSettings.Settings.reset()
        }
    }
}
