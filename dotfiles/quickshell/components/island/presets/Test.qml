pragma ComponentBehavior: Bound

import QtQuick
import "../components"
import "../components/notification"
import "../theme"

Preset {
    id: root
    centerLeftIcon: effectiveState === "compact"

    leftIcon: Component {
        Image {
            source: "../../../assets/icons/dot 1.svg"
            fillMode: Image.PreserveAspectFit
        }
    }

    rightIcon: effectiveState !== "compact" ? rightIconComponent : null

    Component {
        id: rightIconComponent
        Image {
            source: "../../../assets/icons/dot 1.svg"
            fillMode: Image.PreserveAspectFit
        }
    }

    compactSize: Qt.size(Geometry.testCompactWidth, Geometry.testCollapsedHeight)
    normalSize: Qt.size(Geometry.testNormalWidth, Geometry.testCollapsedHeight)
    expandedSize: Qt.size(Geometry.testExpandedWidth, Geometry.testExpandedHeight)

    function cycleState(): void {
        const index = supportedStates.indexOf(effectiveState);
        stateRequested(supportedStates[(index + 1) % supportedStates.length]);
    }

    // Diagnostic labels only; these are not Figma preset designs.
    compactContent: Component {
        Item {}
    }

    normalContent: Component {
        FadingText {
            value: "Test preset"
            font: Typography.compactLabel
            color: Colors.textPrimary
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            textFormat: Text.PlainText
            wrapMode: Text.NoWrap
            elide: Text.ElideRight
        }
    }

    expandedContent: Component {
        NotificationContent {
            title: "Island Test"
            body: "Expandable notification. Tap the island to view this notification body."
            imageSource: Qt.resolvedUrl("../../../assets/notification-test.png")
            onCloseRequested: root.stateRequested(root.compactEnabled ? "compact" : "normal")
            onOpenRequested: {
                console.log("Test notification: Open App");
                root.stateRequested("normal");
            }
        }
    }

    TapHandler {
        enabled: root.effectiveState !== "expanded"
        onTapped: root.cycleState()
    }

}
