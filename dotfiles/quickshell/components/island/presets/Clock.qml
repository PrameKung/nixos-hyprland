pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../theme"

Text {
    // Figma 14:215: the presentation style owns surface and content padding.
    text: Qt.formatDateTime(clock.date, "h:mm AP")
    textFormat: Text.PlainText
    font: Typography.compactLabel
    color: Colors.textPrimary
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
    wrapMode: Text.NoWrap
    elide: Text.ElideRight

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
