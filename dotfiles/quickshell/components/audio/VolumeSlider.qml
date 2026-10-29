import QtQuick

Item {
    id: root

    property real value: 0
    property real minimum: 0
    property real maximum: 1.5
    property color accentColor: "#8ab4f8"

    signal valueRequested(real value)

    readonly property real range: Math.max(0.001, maximum - minimum)
    readonly property real position: Math.max(0, Math.min(1, (value - minimum) / range))

    function requestAt(pointerX) {
        const position = Math.max(0, Math.min(1, pointerX / Math.max(1, width)));
        valueRequested(minimum + position * range);
    }

    implicitWidth: 180
    implicitHeight: 28

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        height: 4
        radius: 2
        color: "#303640"

        Rectangle {
            width: root.position * parent.width
            height: parent.height
            radius: parent.radius
            color: root.accentColor
        }
    }

    Rectangle {
        x: root.position * (parent.width - width)
        anchors.verticalCenter: parent.verticalCenter
        width: 14
        height: 14
        radius: 7
        color: sliderMouse.pressed ? Qt.lighter(root.accentColor, 1.2) : root.accentColor
    }

    MouseArea {
        id: sliderMouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        preventStealing: true

        onPressed: mouse => root.requestAt(mouse.x)
        onPositionChanged: mouse => {
            if (pressed)
                root.requestAt(mouse.x);
        }
    }
}
