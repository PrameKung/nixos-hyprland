pragma ComponentBehavior: Bound

import QtQuick
import "../../theme"

Rectangle {
    id: root

    property string text
    property bool accent: false
    property color accentColor: "transparent"
    readonly property bool hasImageAccent: accent && accentColor.a > 0
    signal clicked()

    implicitHeight: NotificationGeometry.buttonHeight
    radius: NotificationGeometry.buttonRadius
    color: hasImageAccent
        ? Qt.rgba(accentColor.r * 0.42, accentColor.g * 0.42, accentColor.b * 0.42, 1)
        : accent ? Colors.openAppBg : Colors.neutralButtonBg

    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        color: root.accent ? Colors.openAppOverlay : Colors.neutralButtonOverlay
        opacity: root.accent ? Colors.openAppOverlayOpacity : Colors.neutralButtonOverlayOpacity
    }

    Text {
        anchors.fill: parent
        anchors.leftMargin: NotificationGeometry.buttonHorizontalPadding
        anchors.rightMargin: NotificationGeometry.buttonHorizontalPadding
        text: root.text
        textFormat: Text.PlainText
        font: Typography.buttonLabel
        color: root.hasImageAccent
            ? Qt.rgba(0.6 + root.accentColor.r * 0.4, 0.6 + root.accentColor.g * 0.4,
                0.6 + root.accentColor.b * 0.4, 1)
            : root.accent ? Colors.openAppForeground : Colors.textPrimary
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        wrapMode: Text.NoWrap
    }

    TapHandler { onTapped: root.clicked() }
}
