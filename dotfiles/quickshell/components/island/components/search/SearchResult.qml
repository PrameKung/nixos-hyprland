pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import "../../theme"

Rectangle {
    id: root
    required property var entry
    property bool selected: false
    signal activated()
    signal hovered()
    implicitHeight: SearchGeometry.rowHeight
    radius: SearchGeometry.rowRadius
    color: selected || hover.hovered ? Colors.tileHoverBg : "transparent"

    RowLayout {
        anchors.fill: parent
        anchors.margins: SearchGeometry.rowPadding
        spacing: SearchGeometry.contentGap
        ClippingRectangle {
            id: iconMask
            Layout.preferredWidth: SearchGeometry.iconSize
            Layout.preferredHeight: SearchGeometry.iconSize
            radius: SearchGeometry.iconRadius
            color: "transparent"
            Image {
                anchors.fill: parent
                source: Quickshell.iconPath(root.entry.icon, "application-x-executable")
                sourceSize.width: SearchGeometry.iconSize
                sourceSize.height: SearchGeometry.iconSize
                fillMode: Image.PreserveAspectFit
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            Text {
                Layout.fillWidth: true
                text: root.entry.name
                textFormat: Text.PlainText
                font: Typography.resultPrimary
                color: Colors.textPrimary
                elide: Text.ElideRight
            }
            Text {
                Layout.fillWidth: true
                text: root.entry.genericName || root.entry.comment || ""
                textFormat: Text.PlainText
                font: Typography.resultSecondary
                color: Colors.textMuted
                elide: Text.ElideRight
            }
        }
    }
    HoverHandler {
        id: hover
        onHoveredChanged: if (hovered) root.hovered()
    }
    TapHandler { onTapped: root.activated() }
}
