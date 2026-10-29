import QtQuick
import QtQuick.Layouts
import "../theme" as Theme

Item {
    id: root

    required property string title
    required property string description
    required property int contentMaxWidth

    Layout.fillWidth: true
    Layout.fillHeight: true

    ColumnLayout {
        anchors.centerIn: parent
        width: Math.min(parent.width, root.contentMaxWidth)
        spacing: 8

        Text {
            Layout.fillWidth: true
            text: root.title
            color: Theme.SettingsTheme.text
            font.family: "Noto Sans"
            font.pixelSize: 28
            font.weight: Font.DemiBold
            horizontalAlignment: Text.AlignHCenter
        }

        Text {
            Layout.fillWidth: true
            text: root.description
            color: Theme.SettingsTheme.secondaryText
            font.family: "Noto Sans"
            font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
        }
    }
}
