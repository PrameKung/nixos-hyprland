import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../theme" as Theme

Item {
    id: root

    required property string title
    property string detail: ""
    property string suffix: ""
    property real from: 0
    property real to: 100
    property real stepSize: 1
    property real value: 0
    property int decimals: 0

    signal valueEdited(real value)

    implicitHeight: 78

    ColumnLayout {
        anchors.fill: parent
        spacing: 7

        RowLayout {
            Layout.fillWidth: true

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1

                Text {
                    Layout.fillWidth: true
                    text: root.title
                    color: Theme.SettingsTheme.text
                    font.family: "Noto Sans"
                    font.pixelSize: 14
                    font.weight: Font.Medium
                }

                Text {
                    Layout.fillWidth: true
                    visible: root.detail.length > 0
                    text: root.detail
                    color: Theme.SettingsTheme.secondaryText
                    font.family: "Noto Sans"
                    font.pixelSize: 10
                    elide: Text.ElideRight
                }
            }

            Text {
                text: Number(root.value).toFixed(root.decimals) + root.suffix
                color: Theme.SettingsTheme.secondaryText
                font.family: "Noto Sans"
                font.pixelSize: 12
                font.weight: Font.Medium
            }
        }

        Slider {
            id: slider

            Layout.fillWidth: true
            from: root.from
            to: root.to
            stepSize: root.stepSize
            value: root.value
            onMoved: root.valueEdited(value)

            background: Rectangle {
                x: slider.leftPadding
                y: slider.topPadding + slider.availableHeight / 2 - height / 2
                width: slider.availableWidth
                height: 4
                radius: 2
                color: Theme.SettingsTheme.disabled

                Rectangle {
                    width: slider.visualPosition * parent.width
                    height: parent.height
                    radius: parent.radius
                    color: Theme.SettingsTheme.primary
                }
            }

            handle: Rectangle {
                x: slider.leftPadding + slider.visualPosition
                    * (slider.availableWidth - width)
                y: slider.topPadding + slider.availableHeight / 2 - height / 2
                width: 18
                height: 18
                radius: 9
                color: Theme.SettingsTheme.surface
                border.width: 1
                border.color: Theme.SettingsTheme.border
                scale: slider.pressed ? 1.12 : 1

                Behavior on scale {
                    SpringAnimation { spring: 8; damping: 1; mass: 0.7 }
                }
            }
        }
    }
}
