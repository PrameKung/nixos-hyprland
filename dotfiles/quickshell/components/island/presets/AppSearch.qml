pragma ComponentBehavior: Bound
import QtQuick
import "../components"
import "../components/search"
import "../theme"

Preset {
    id: root
    wantsKeyboardFocus: effectiveState === "expanded"
    normalSize: Qt.size(140, 36)
    expandedSize: Qt.size(480, 334)
    leftIcon: Component {
        Image {
            source: "../../../assets/icons/search 1.svg"
            fillMode: Image.PreserveAspectFit
        }
    }
    normalContent: Component {
        Text {
            text: "Search"
            font: Typography.primaryLabel
            color: Colors.textPrimary
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
    }
    expandedContent: Component {
        SearchContent { onDismissed: root.dismissRequested() }
    }
    TapHandler {
        enabled: root.effectiveState !== "expanded" && root.expandedEnabled
        onTapped: root.stateRequested("expanded")
    }
}
