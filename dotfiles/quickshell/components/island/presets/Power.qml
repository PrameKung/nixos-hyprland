pragma ComponentBehavior: Bound
import QtQuick
import "../components"
import "../components/power"
import "../theme"
import "../services" as Services

Preset {
    id: root
    wantsKeyboardFocus: effectiveState === "expanded"
    normalSize: Qt.size(Geometry.pillCompactWidth, Geometry.pillCompactHeight)
    expandedSize: Qt.size(PowerGeometry.panelWidth, PowerGeometry.panelHeight)
    leftIcon: Component {
        Image {
            source: "../../../assets/icons/power 1.svg"
            fillMode: Image.PreserveAspectFit
        }
    }
    normalContent: Component {
        Text {
            text: "Power"
            font: Typography.primaryLabel
            color: Colors.textPrimary
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
    }
    expandedContent: Component {
        PowerContent {
            onDismissed: root.dismissRequested()
            onActivated: action => {
                root.dismissRequested();
                Services.PowerActions.activate(action);
            }
        }
    }
    TapHandler {
        enabled: root.effectiveState !== "expanded" && root.expandedEnabled
        onTapped: root.stateRequested("expanded")
    }
}
