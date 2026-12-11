pragma ComponentBehavior: Bound

import QtQuick
import "../animations" as IslandAnimations
import "../theme"

Item {
    id: root

    property bool wantsKeyboardFocus: false
    property bool dismissOnOutsideClick: wantsKeyboardFocus
    property string outsideClickState: ""
    property string requestedState: "normal"
    property var targetScreen: null
    property Component compactContent
    property Component normalContent
    property Component expandedContent
    property Component leftIcon
    property Component rightIcon
    property bool centerLeftIcon: false
    readonly property Item leftIconItem: leftIconLoader.item
    readonly property Item rightIconItem: rightIconLoader.item
    property bool compactEnabled: true
    property bool expandedEnabled: true
    property int expandedSideInset: Geometry.pillExpandedContentInset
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

    opacity: 0
    Component.onCompleted: fade.start()
    onEffectiveStateChanged: {
        if (fade?.targetItem)
            fade.restart();
    }

    IslandAnimations.TextFade {
        id: fade
        targetItem: root
        fadeOut: false
    }

    signal stateRequested(string targetState)
    signal dismissRequested()
    signal outsideClicked()

    onOutsideClicked: {
        if (outsideClickState)
            stateRequested(outsideClickState);
        else
            dismissRequested();
    }

    // Super shortcuts can open compositor UI without changing window focus.
    // Unhandled modifier presses from the focused content bubble up here.
    Keys.onPressed: event => {
        event.accepted = false;
        if (root.wantsKeyboardFocus && !event.isAutoRepeat
            && (event.key === Qt.Key_Meta || event.key === Qt.Key_Super_L
                || event.key === Qt.Key_Super_R))
            Qt.callLater(() => root.dismissRequested());
    }

    function componentForState(name: string): Component {
        switch (name) {
        case "compact": return compactContent;
        case "normal": return normalContent;
        case "expanded": return expandedContent;
        default: return null;
        }
    }

    // Preferred content size only. Hosts supply surface geometry and padding.
    implicitWidth: preferredSurfaceSize.width > 0 ? 0
        : (contentItem ? contentItem.implicitWidth : 0)
            + leftIconLoader.width + rightIconLoader.width
    implicitHeight: preferredSurfaceSize.height > 0 ? 0
        : Math.max(contentItem ? contentItem.implicitHeight : 0,
            leftIconLoader.height, rightIconLoader.height)

    Loader {
        id: leftIconLoader
        anchors.left: root.centerLeftIcon ? undefined : parent.left
        anchors.horizontalCenter: root.centerLeftIcon ? parent.horizontalCenter : undefined
        anchors.verticalCenter: parent.verticalCenter
        width: root.effectiveState !== "expanded" && root.leftIcon ? Geometry.presetIconSize : 0
        height: width
        sourceComponent: root.effectiveState !== "expanded" ? root.leftIcon : null
    }

    Loader {
        id: rightIconLoader
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: root.effectiveState !== "expanded" && root.rightIcon ? Geometry.presetIconSize : 0
        height: width
        sourceComponent: root.effectiveState !== "expanded" ? root.rightIcon : null
    }

    Loader {
        id: contentLoader
        anchors.fill: parent
        anchors.leftMargin: root.centerLeftIcon ? 0 : leftIconLoader.width
        anchors.rightMargin: rightIconLoader.width
        sourceComponent: root.componentForState(root.effectiveState)
    }
}
