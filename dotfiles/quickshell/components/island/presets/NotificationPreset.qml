import QtQuick
import QtQuick.Layouts
import "../templates" as Templates
import "../theme" as Theme

Templates.StandardTemplate {
    id: root

    property var targetScreen: null
    property var eventData: ({})

    readonly property var payload: eventData?.payload ?? ({})
    readonly property string appName: typeof payload.appName === "string"
        && payload.appName.length > 0 ? payload.appName : "Notification"
    readonly property string title: typeof payload.title === "string"
        && payload.title.length > 0 ? payload.title : "Notification"
    readonly property string body: typeof payload.body === "string"
        ? payload.body : ""
    readonly property string description: body.length > 0
        ? `${title}\n${body}` : title
    readonly property url notificationIcon: payload.iconSource
        ?? Qt.resolvedUrl("../../../assets/icons/bell.svg")

    templateWidth: 210
    expandedWidth: 320
    expandedHeight: 120
    leftIconSource: notificationIcon
    compactIconSource: notificationIcon
    primaryText: title

    expandedContent: Component {
        RowLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 10

            Templates.TemplateIcon {
                Layout.alignment: Qt.AlignTop
                iconSource: root.notificationIcon
                iconColor: Theme.Colors.icon
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                spacing: 3

                Text {
                    Layout.fillWidth: true
                    text: root.appName
                    color: Theme.Colors.foreground
                    font.family: "Inter"
                    font.pixelSize: 14
                    font.weight: Font.Bold
                    elide: Text.ElideRight
                }

                Text {
                    Layout.fillWidth: true
                    text: root.description
                    color: Theme.Colors.foreground
                    opacity: 0.8
                    font.family: "Inter"
                    font.pixelSize: 12
                    textFormat: Text.PlainText
                    wrapMode: Text.Wrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                }
            }
        }
    }
}
