pragma ComponentBehavior: Bound

import QtQuick

Item {
    id: root

    property string requestedState: "normal"
    property Component compactContent
    property Component normalContent
    property Component expandedContent
    property bool compactEnabled: true
    property bool expandedEnabled: true
    // Optional outer-size hints for floating styles; zero uses style defaults.
    property size compactSize: Qt.size(0, 0)
    property size normalSize: Qt.size(0, 0)
    property size expandedSize: Qt.size(0, 0)
    readonly property size preferredSurfaceSize: effectiveState === "compact" ? compactSize
        : effectiveState === "expanded" ? expandedSize : normalSize

    // A supplied slot declares support. Prefer normal for unavailable states,
    // then compact, then expanded. With no slots, render no content.
    readonly property var supportedStates: ["compact", "normal", "expanded"]
        .filter(name => (name !== "compact" || compactEnabled)
            && (name !== "expanded" || expandedEnabled)
            && componentForState(name) !== null)
    readonly property string effectiveState: supportedStates.includes(requestedState)
        ? requestedState
        : supportedStates.includes("normal") ? "normal"
        : supportedStates.includes("compact") ? "compact"
        : supportedStates.includes("expanded") ? "expanded" : ""
    readonly property Item contentItem: contentLoader.item

    signal stateRequested(string targetState)
    signal dismissRequested()

    function componentForState(name: string): Component {
        switch (name) {
        case "compact": return compactContent;
        case "normal": return normalContent;
        case "expanded": return expandedContent;
        default: return null;
        }
    }

    // Preferred content size only. Hosts supply surface geometry and padding.
    implicitWidth: preferredSurfaceSize.width > 0 ? 0 : contentItem ? contentItem.implicitWidth : 0
    implicitHeight: preferredSurfaceSize.height > 0 ? 0 : contentItem ? contentItem.implicitHeight : 0

    Loader {
        id: contentLoader
        anchors.fill: parent
        sourceComponent: root.componentForState(root.effectiveState)
    }
}
