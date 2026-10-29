import QtQuick
import "../templates" as IslandTemplates
import "../theme" as Theme

Item {
    id: root

    required property var targetScreen
    required property var activeEvent

    property url displayedIconSource: ""
    property color displayedIconColor: Theme.Colors.icon

    readonly property bool hasEvent: activeEvent !== null
    readonly property url presetSource: hasEvent
        ? registry.sourceFor(activeEvent?.preset)
        : ""
    readonly property url iconSource: compactLoader.item?.compactIconSource ?? ""
    readonly property color iconColor: compactLoader.item?.compactIconColor
        ?? Theme.Colors.icon
    readonly property bool targetHasIcon: hasEvent
        && iconSource.toString().length > 0
    readonly property real radius: iconModule.radius

    visible: targetHasIcon || displayedIconSource.toString().length > 0
    implicitWidth: 36
    implicitHeight: iconModule.implicitHeight

    function finishContraction() {
        if (!targetHasIcon)
            displayedIconSource = "";
    }

    onIconSourceChanged: {
        if (iconSource.toString().length > 0) {
            displayedIconSource = iconSource;
            displayedIconColor = iconColor;
        }
    }

    onIconColorChanged: {
        if (targetHasIcon)
            displayedIconColor = iconColor;
    }

    PresetRegistry {
        id: registry
    }

    Loader {
        id: compactLoader

        active: root.hasEvent
        visible: false
        source: root.presetSource
    }

    Binding {
        target: compactLoader.item
        property: "targetScreen"
        value: root.targetScreen
        when: compactLoader.item !== null
    }

    Binding {
        target: compactLoader.item
        property: "eventData"
        value: root.activeEvent
        when: compactLoader.item !== null
    }

    IslandTemplates.IconModule {
        id: iconModule

        anchors.fill: parent
        iconSource: root.displayedIconSource
        iconColor: root.displayedIconColor
    }
}
