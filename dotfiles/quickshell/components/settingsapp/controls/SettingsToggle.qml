import QtQuick
import QtQuick.Layouts
import "../theme" as Theme

Item {
    id: root

    required property string title
    property string detail: ""
    property bool checked: false

    signal toggled(bool checked)

    implicitHeight: detail.length > 0 ? 58 : 48

    RowLayout {
        anchors.fill: parent
        spacing: 16

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Text {
                Layout.fillWidth: true
                text: root.title
                color: Theme.SettingsTheme.text
                font.family: "Noto Sans"
                font.pixelSize: 14
                font.weight: Font.Medium
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                visible: root.detail.length > 0
                text: root.detail
                color: Theme.SettingsTheme.secondaryText
                font.family: "Noto Sans"
                font.pixelSize: 11
                wrapMode: Text.Wrap
            }
        }

        Rectangle {
            id: toggle

            Layout.preferredWidth: 42
            Layout.preferredHeight: 24
            radius: height / 2
            color: root.checked ? Theme.SettingsTheme.primary
                : Theme.SettingsTheme.disabled
            scale: toggleMouse.pressed ? 0.94 : 1

            Behavior on color { ColorAnimation { duration: 120 } }
            Behavior on scale {
                SpringAnimation { spring: 7; damping: 1; mass: 0.8 }
            }

            Rectangle {
                width: 20
                height: 20
                radius: 10
                y: 2
                x: root.checked ? parent.width - width - 2 : 2
                color: Theme.SettingsTheme.surface

                Behavior on x {
                    SpringAnimation { spring: 7; damping: 1; mass: 0.7 }
                }
            }

            MouseArea {
                id: toggleMouse

                anchors.fill: parent
                anchors.margins: -8
                cursorShape: Qt.PointingHandCursor
                onPressed: mouse => mouse.accepted = true
                onClicked: root.toggled(!root.checked)
            }
        }
    }
}
