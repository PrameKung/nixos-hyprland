import QtQuick
import QtQuick.Layouts
import "../theme" as Theme

Rectangle {
    id: root

    default property alias content: sectionContent.data
    property string title: ""

    implicitHeight: sectionContent.implicitHeight + 28
    radius: 14
    color: Theme.SettingsTheme.section
    border.width: 1
    border.color: Theme.SettingsTheme.border

    ColumnLayout {
        id: sectionContent

        anchors.fill: parent
        anchors.margins: 14
        spacing: 8

        Text {
            Layout.fillWidth: true
            visible: root.title.length > 0
            text: root.title
            color: Theme.SettingsTheme.secondaryText
            font.family: "Noto Sans"
            font.pixelSize: 11
            font.weight: Font.DemiBold
            font.capitalization: Font.AllUppercase
            font.letterSpacing: 0.4
        }
    }
}
