pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic as Controls
import "../theme"

Item {
    id: root

    required property real level
    required property bool available
    required property string label
    property bool zeroFill: false
    property bool commitOnRelease: false
    signal adjusted(real value)

    Controls.Slider {
        id: slider

        property real fillFraction: root.zeroFill ? 0 : visualPosition
        property real pending: -1

        anchors {
            left: parent.left
            leftMargin: Geometry.sliderTrackInset
            right: percentage.left
            rightMargin: Geometry.sliderTrackInset
            top: parent.top
            bottom: parent.bottom
        }
        padding: 0
        enabled: root.available
        from: 0
        to: 1
        stepSize: 0.01
        Accessible.name: root.label
        onMoved: {
            if (root.commitOnRelease && pressed)
                pending = value;
            else
                root.adjusted(value);
        }
        onPressedChanged: {
            if (!pressed && pending >= 0) {
                const valueToCommit = pending;
                pending = -1;
                root.adjusted(valueToCommit);
            }
        }

        handle: Item {}

        Binding on value {
            when: !slider.pressed
            value: root.level
            restoreMode: Binding.RestoreNone
        }

        Behavior on fillFraction {
            enabled: !slider.pressed
            NumberAnimation {
                duration: Geometry.selectionMoveDuration
                easing.type: Easing.OutCubic
            }
        }

        background: Rectangle {
            y: (slider.height - height) / 2
            width: slider.width
            height: Geometry.sliderTrackHeight
            radius: height / 2
            color: Colors.sliderTrack

            Rectangle {
                width: parent.width * slider.fillFraction
                height: parent.height
                radius: parent.radius
                color: Colors.textPrimary
            }
        }
    }

    Text {
        id: percentage
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: Geometry.sliderPercentageWidth
        text: root.available ? Math.round(slider.fillFraction * 100) : "—"
        font: Typography.sliderPercentage
        color: Colors.textPrimary
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
    }
}
