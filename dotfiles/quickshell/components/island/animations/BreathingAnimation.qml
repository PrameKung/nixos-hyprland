import QtQuick

SequentialAnimation {
    id: root

    required property Item targetItem

    property bool active: false
    property real peakScale: 1.18
    property int halfDuration: 700

    running: active
    loops: Animation.Infinite

    NumberAnimation {
        target: root.targetItem
        property: "scale"
        to: root.peakScale
        duration: root.halfDuration
        easing.type: Easing.InOutSine
    }

    NumberAnimation {
        target: root.targetItem
        property: "scale"
        to: 1
        duration: root.halfDuration
        easing.type: Easing.InOutSine
    }

    onRunningChanged: {
        if (!running)
            targetItem.scale = 1;
    }
}
