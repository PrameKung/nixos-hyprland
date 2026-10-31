pragma ComponentBehavior: Bound

import QtQuick
import "../../theme"

Rectangle {
    id: root

    property string text
    property bool accent: false
    signal clicked()

    implicitHeight: Geometry.notificationButtonHeight
    radius: Geometry.notificationButtonRadius
    color: accent ? Colors.openAppBg : Colors.neutralButtonBg

    Rectangle {
        anchors.fill: parent
        radius: parent.radius
        color: root.accent ? Colors.openAppOverlay : Colors.neutralButtonOverlay
        opacity: root.accent ? Colors.openAppOverlayOpacity : Colors.neutralButtonOverlayOpacity
    }

    Text {
        anchors.fill: parent
        anchors.leftMargin: Geometry.notificationButtonHorizontalPadding
        anchors.rightMargin: Geometry.notificationButtonHorizontalPadding
        text: root.text
        textFormat: Text.PlainText
        font: Typography.buttonLabel
        color: root.accent ? Colors.openAppForeground : Colors.textPrimary
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        wrapMode: Text.NoWrap
    }

    TapHandler { onTapped: root.clicked() }
}
