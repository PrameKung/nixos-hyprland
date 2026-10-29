import QtQuick
import "." as Templates
import "../theme" as Theme

Rectangle {
    id: root

    required property url iconSource

    property color iconColor: Theme.Colors.icon

    readonly property bool hasIcon: iconSource.toString().length > 0

    visible: hasIcon
    implicitWidth: hasIcon ? 36 : 0
    implicitHeight: 36
    radius: Math.min(width, height) / 2
    color: Theme.Colors.background
    border.width: 1
    border.color: Theme.Colors.border
    antialiasing: true
    clip: true

    Templates.TemplateIcon {
        anchors.centerIn: parent
        iconSource: root.iconSource
        iconColor: root.iconColor
    }
}
