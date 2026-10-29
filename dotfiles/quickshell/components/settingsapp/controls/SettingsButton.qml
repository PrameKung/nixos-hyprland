import QtQuick
import QtQuick.Controls.Basic
import "../theme" as Theme

Button {
    id: root

    implicitHeight: 34
    leftPadding: 14
    rightPadding: 14
    hoverEnabled: true

    contentItem: Text {
        text: root.text
        color: root.enabled ? Theme.SettingsTheme.controlText
            : Theme.SettingsTheme.disabled
        font.family: "Noto Sans"
        font.pixelSize: 12
        font.weight: Font.Medium
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    background: Rectangle {
        radius: 8
        color: root.down ? Qt.darker(Theme.SettingsTheme.control, 1.08)
            : root.hovered ? Qt.lighter(Theme.SettingsTheme.control, 1.04)
            : Theme.SettingsTheme.control
        border.width: 1
        border.color: Theme.SettingsTheme.border

        Behavior on color {
            ColorAnimation { duration: 100 }
        }
    }
}
