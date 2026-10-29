import QtQuick
import QtQuick.Layouts
import "." as Templates
import "../animations" as IslandAnimations
import "../theme" as Theme

Rectangle {
    id: root

    required property string primaryText
    required property real templateWidth

    property real expandedWidth: 240
    property real expandedHeight: 120
    property int expandedTimeout: 3000
    property bool expanded: false
    property bool suppressNextToggle: false
    property Component expandedContent: null
    property real contentPaddingX: 9
    property real contentPaddingY: 6
    property color primaryTextColor: Theme.Colors.foreground
    property url leftIconSource: ""
    property url rightIconSource: ""
    property url compactIconSource: ""
    property color leftIconColor: Theme.Colors.icon
    property color rightIconColor: Theme.Colors.icon
    property color compactIconColor: leftIconColor
    property string leftIconAnimation: "none"
    property string rightIconAnimation: "none"
    property bool animatePrimaryTextPosition: false
    readonly property real primaryTextStatusOffset:
        (leftIconSource.toString().length > 0 ? 12 : 0)
        - (rightIconSource.toString().length > 0 ? 12 : 0)
    property real previousPrimaryTextStatusOffset: primaryTextStatusOffset
    property real primaryTextTranslation: 0
    property bool primaryTextPositionReady: false
    readonly property bool hasExpandedContent: expandedContent !== null
    readonly property bool effectiveExpanded: expanded && hasExpandedContent
    readonly property bool ownsSizeTransition: hasExpandedContent

    implicitWidth: effectiveExpanded ? expandedWidth : templateWidth
    implicitHeight: effectiveExpanded ? expandedHeight : 36
    radius: Math.min(effectiveExpanded ? 24 : 18, width / 2)
    color: Theme.Colors.background
    border.width: 1
    border.color: Theme.Colors.border
    antialiasing: true
    clip: true

    function registerInteraction(): void {
        if (expanded)
            inactivityTimer.restart();
    }

    onExpandedChanged: {
        if (expanded && !hasExpandedContent)
            expanded = false;
    }

    onExpandedContentChanged: {
        if (!hasExpandedContent)
            expanded = false;
    }

    onPrimaryTextStatusOffsetChanged: {
        if (!primaryTextPositionReady || !animatePrimaryTextPosition) {
            previousPrimaryTextStatusOffset = primaryTextStatusOffset;
            return;
        }

        primaryTextTranslation += previousPrimaryTextStatusOffset
            - primaryTextStatusOffset;
        previousPrimaryTextStatusOffset = primaryTextStatusOffset;
        primaryTextTranslationAnimation.restart();
    }

    Component.onCompleted: primaryTextPositionReady = true

    NumberAnimation {
        id: primaryTextTranslationAnimation

        target: root
        property: "primaryTextTranslation"
        to: 0
        duration: 220
        easing.type: Easing.OutCubic
    }

    Behavior on implicitWidth {
        IslandAnimations.ExpansionTransition {}
    }

    Behavior on implicitHeight {
        IslandAnimations.ExpansionTransition {}
    }

    Behavior on radius {
        IslandAnimations.ExpansionTransition {}
    }

    TapHandler {
        enabled: root.hasExpandedContent

        onPressedChanged: {
            if (pressed)
                root.registerInteraction();
        }

        onTapped: {
            if (root.suppressNextToggle) {
                root.suppressNextToggle = false;
                return;
            }

            root.expanded = !root.expanded;
        }
    }

    Timer {
        id: inactivityTimer

        interval: root.expandedTimeout
        running: root.effectiveExpanded
        repeat: false
        onTriggered: root.expanded = false
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: root.contentPaddingX
        anchors.rightMargin: root.contentPaddingX
        anchors.topMargin: root.contentPaddingY
        anchors.bottomMargin: root.contentPaddingY
        spacing: 0
        visible: !root.effectiveExpanded

        Templates.TemplateIcon {
            iconSource: root.leftIconSource
            iconColor: root.leftIconColor
            animationName: root.leftIconAnimation
        }

        Text {
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            text: root.primaryText
            color: root.primaryTextColor
            font.family: "Inter"
            font.pixelSize: 14
            font.weight: Font.Bold
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            wrapMode: Text.NoWrap
            elide: Text.ElideRight

            transform: Translate {
                x: root.animatePrimaryTextPosition
                    ? root.primaryTextTranslation
                    : 0
            }
        }

        Templates.TemplateIcon {
            iconSource: root.rightIconSource
            iconColor: root.rightIconColor
            animationName: root.rightIconAnimation
        }
    }

    Loader {
        anchors.fill: parent
        visible: root.effectiveExpanded
        active: root.effectiveExpanded
        sourceComponent: root.expandedContent
    }
}
