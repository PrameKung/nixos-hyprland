import QtQuick
import Quickshell
import "../calendar" as CalendarComponents

Rectangle {
    id: root

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    implicitWidth: clockText.implicitWidth + 16
    implicitHeight: 28
    radius: 8
    color: clockMouse.containsMouse || calendar.visible ? "#303640" : "#20242b"

    Text {
        id: clockText
        anchors.centerIn: parent
        text: Qt.formatDateTime(clock.date, "ddd, d MMM  HH:mm")
        color: "#e6e9ef"
        font.family: "Noto Sans"
        font.pixelSize: 12
        font.weight: Font.Medium
    }

    MouseArea {
        id: clockMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: calendar.visible = !calendar.visible
    }

    CalendarComponents.Calendar {
        id: calendar
        anchorItem: root
        currentDate: clock.date
    }
}
