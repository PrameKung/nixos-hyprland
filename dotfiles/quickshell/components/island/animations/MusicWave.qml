import QtQuick

Item {
    id: root

    required property color barColor

    property bool active: false
    property real lowHeight: 5
    property real highHeight: 12
    readonly property real midHeight: (lowHeight + highHeight) / 2
    readonly property real waveAmplitude: (highHeight - lowHeight) / 2
    property int cycleDuration: 1200
    property real wavePhase: 0

    implicitWidth: 20
    implicitHeight: 20

    onActiveChanged: {
        if (active)
            wavePhase = 0;
    }

    function heightAt(index): real {
        if (!active)
            return lowHeight;

        return midHeight + waveAmplitude * Math.cos(wavePhase
            - index * Math.PI / 2);
    }

    NumberAnimation on wavePhase {
        running: root.active
        from: 0
        to: Math.PI * 2
        duration: root.cycleDuration
        loops: Animation.Infinite
        easing.type: Easing.Linear
    }

    Row {
        anchors.centerIn: parent
        spacing: 1

        Repeater {
            model: 5

            Rectangle {
                required property int index

                width: 3
                height: root.heightAt(index)
                radius: width / 2
                color: root.barColor
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }
}
