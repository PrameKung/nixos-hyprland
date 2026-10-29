import QtQuick

SequentialAnimation {
    id: root

    required property Item targetItem

    property bool active: false
    property real minimumOpacity: 0.25
    property int halfDuration: 700

    running: active
    loops: Animation.Infinite

    NumberAnimation {
        target: root.targetItem
        property: "opacity"
        to: root.minimumOpacity
        duration: root.halfDuration
        easing.type: Easing.InOutSine
    }

    NumberAnimation {
        target: root.targetItem
        property: "opacity"
        to: 1
        duration: root.halfDuration
        easing.type: Easing.InOutSine
    }

    onRunningChanged: {
        if (!running)
            targetItem.opacity = 1;
    }
}
