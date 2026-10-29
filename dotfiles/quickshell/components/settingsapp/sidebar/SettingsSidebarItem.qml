import QtQuick
import QtQuick.Layouts
import "../theme" as Theme

Item {
    id: root

    required property string tabId
    required property string title
    property string subtitle: ""
    property string iconName: ""
    property bool compact: false
    property bool selected: false
    property color iconBackground: Theme.SettingsTheme.primary

    signal activated(string tabId)

    implicitHeight: 44

    Rectangle {
        anchors.fill: parent
        radius: 12
        color: root.selected ? Theme.SettingsTheme.navigationSelection
            : itemMouse.containsMouse ? Theme.SettingsTheme.navigationHover
            : "transparent"
        opacity: itemMouse.pressed ? 0.72 : 1

        Behavior on color {
            ColorAnimation { duration: 100 }
        }

        RowLayout {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 8
            width: root.compact ? 26 : parent.width - 16
            height: parent.height
            spacing: root.compact ? 0 : 12

            Rectangle {
                Layout.preferredWidth: 26
                Layout.preferredHeight: 26
                radius: 8
                color: root.iconBackground

                Image {
                    anchors.centerIn: parent
                    width: 16
                    height: 16
                    source: root.iconName.length > 0
                        ? Qt.resolvedUrl("../../../assets/icons/" + root.iconName)
                        : ""
                    sourceSize.width: width
                    sourceSize.height: height
                    fillMode: Image.PreserveAspectFit
                }
            }

            Text {
                visible: !root.compact
                Layout.fillWidth: true
                text: root.title
                color: Theme.SettingsTheme.text
                font.family: "Noto Sans"
                font.pixelSize: 13
                font.weight: Font.Medium
                elide: Text.ElideRight
            }

            Text {
                visible: !root.compact && root.subtitle.length > 0
                text: root.subtitle
                color: Theme.SettingsTheme.secondaryText
                font.family: "Noto Sans"
                font.pixelSize: 10
                font.weight: Font.Regular
                elide: Text.ElideRight
                horizontalAlignment: Text.AlignRight
            }
        }

        MouseArea {
            id: itemMouse

            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.activated(root.tabId)
        }
    }
}
