import QtQuick

SequentialAnimation {
    id: root

    property Item targetItem
    property bool fadeOut: true
    readonly property int fadeDuration: 240
    signal midpoint()

    NumberAnimation {
        target: root.targetItem
        property: "opacity"
        to: 0
        duration: root.fadeOut ? root.fadeDuration : 0
        easing.type: Easing.Linear
    }
    ScriptAction { script: root.midpoint() }
    NumberAnimation {
        target: root.targetItem
        property: "opacity"
        to: 1
        duration: root.fadeDuration
        easing.type: Easing.Linear
    }
}
