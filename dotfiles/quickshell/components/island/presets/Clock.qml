pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../components"
import "../theme"

Preset {
    normalSize: Qt.size(140, 36)
    // Figma 14:215: clock currently supports only the normal label state.
    normalContent: Component {
        FadingText {
            value: Qt.formatDateTime(clock.date, "h:mm AP")
            animateChanges: false
            textFormat: Text.PlainText
            font: Typography.compactLabel
            color: Colors.textPrimary
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            wrapMode: Text.NoWrap
            elide: Text.ElideRight
        }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
