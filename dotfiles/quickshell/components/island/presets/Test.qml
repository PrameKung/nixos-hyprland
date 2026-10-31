pragma ComponentBehavior: Bound

import QtQuick
import "../components"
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
        requestedState = supportedStates[(index + 1) % supportedStates.length];
    }

    // Diagnostic labels only; these are not Figma preset designs.
    compactContent: Component {
        Item {}
    }

    normalContent: Component {
        Text {
            text: "Test preset"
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
        Text {
            text: "Expanded"
            font: Typography.compactLabel
            color: Colors.textPrimary
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            textFormat: Text.PlainText
            wrapMode: Text.NoWrap
            elide: Text.ElideRight
        }
    }

    TapHandler {
        onTapped: root.cycleState()
    }

}
