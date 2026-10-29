import QtQuick
import QtQuick.Effects
import "../animations" as IslandAnimations

Item {
    id: root

    required property url iconSource
    required property color iconColor
    // Supported names: "none", "appear", "breathe", "beeping", "music-wave".
    property string animationName: "none"

    readonly property bool hasIcon: iconSource.toString().length > 0
    readonly property bool animateAppearance: animationName === "appear"
        || animationName === "breathe" || animationName === "beeping"
        || animationName === "music-wave"
    readonly property bool breathe: animationName === "breathe"
    readonly property bool beeping: animationName === "beeping"
    readonly property bool musicWave: animationName === "music-wave"

    visible: hasIcon || opacity > 0.01
    implicitWidth: hasIcon ? 24 : 0
    implicitHeight: hasIcon ? 24 : 0
    opacity: hasIcon ? 1 : 0
    scale: hasIcon ? 1 : 0.72

    Behavior on opacity {
        enabled: root.animateAppearance

        NumberAnimation {
            duration: 180
            easing.type: Easing.OutCubic
        }
    }

    Behavior on scale {
        enabled: root.animateAppearance

        NumberAnimation {
            duration: 220
            easing.type: Easing.OutBack
        }
    }

    Item {
        id: breathingIcon

        anchors.centerIn: parent
        width: 20
        height: 20

        Image {
            anchors.fill: parent
            visible: !root.musicWave
            source: root.iconSource
            fillMode: Image.PreserveAspectFit
            smooth: true
            layer.enabled: root.hasIcon
            layer.effect: MultiEffect {
                colorization: 1
                colorizationColor: root.iconColor
            }
        }
    }

    IslandAnimations.BreathingAnimation {
        targetItem: breathingIcon
        active: root.breathe && root.hasIcon
    }

    IslandAnimations.BeepingAnimation {
        targetItem: breathingIcon
        active: root.beeping && root.hasIcon
    }

    IslandAnimations.MusicWave {
        anchors.centerIn: parent
        barColor: root.iconColor
        active: root.musicWave && root.hasIcon
        visible: root.musicWave
    }
}
