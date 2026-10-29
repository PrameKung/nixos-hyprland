import QtQuick
import QtQuick.Layouts
import Quickshell

PopupWindow {
    id: root

    required property var anchorItem
    required property date currentDate

    property date visibleMonth: new Date(currentDate.getFullYear(), currentDate.getMonth(), 1)

    function monthTitle() {
        return Qt.formatDate(visibleMonth, "MMMM yyyy");
    }

    function shiftMonth(amount) {
        visibleMonth = new Date(visibleMonth.getFullYear(), visibleMonth.getMonth() + amount, 1);
    }

    function dayNumber(index) {
        const firstDay = new Date(visibleMonth.getFullYear(), visibleMonth.getMonth(), 1).getDay();
        return index - firstDay + 1;
    }

    function dayDate(index) {
        return new Date(visibleMonth.getFullYear(), visibleMonth.getMonth(), dayNumber(index));
    }

    function isCurrentMonth(index) {
        return dayDate(index).getMonth() === visibleMonth.getMonth();
    }

    function isToday(index) {
        const date = dayDate(index);
        return date.getFullYear() === currentDate.getFullYear()
            && date.getMonth() === currentDate.getMonth()
            && date.getDate() === currentDate.getDate();
    }

    visible: false
    implicitWidth: 290
    implicitHeight: 330
    color: "transparent"
    grabFocus: true

    anchor.item: anchorItem
    anchor.edges: Edges.Top | Edges.Right
    anchor.gravity: Edges.Bottom | Edges.Right
    anchor.margins.top: 6

    onVisibleChanged: {
        if (visible)
            visibleMonth = new Date(currentDate.getFullYear(), currentDate.getMonth(), 1);
    }

    Rectangle {
        anchors.fill: parent
        radius: 12
        color: "#15181d"
        border.width: 1
        border.color: "#303640"

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 12

            RowLayout {
                Layout.fillWidth: true

                Text {
                    Layout.fillWidth: true
                    text: root.monthTitle()
                    color: "#e6e9ef"
                    font.family: "Noto Sans"
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                }

                Rectangle {
                    width: 28
                    height: 28
                    radius: 7
                    color: previousMouse.containsMouse ? "#303640" : "#20242b"

                    Text { anchors.centerIn: parent; text: "‹"; color: "#cdd1d8"; font.pixelSize: 20 }
                    MouseArea {
                        id: previousMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.shiftMonth(-1)
                    }
                }

                Rectangle {
                    width: 28
                    height: 28
                    radius: 7
                    color: nextMouse.containsMouse ? "#303640" : "#20242b"

                    Text { anchors.centerIn: parent; text: "›"; color: "#cdd1d8"; font.pixelSize: 20 }
                    MouseArea {
                        id: nextMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.shiftMonth(1)
                    }
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 7
                columnSpacing: 0
                rowSpacing: 4

                Repeater {
                    model: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
                    Text {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: modelData
                        color: "#737985"
                        font.family: "Noto Sans"
                        font.pixelSize: 10
                    }
                }

                Repeater {
                    model: 42
                    Rectangle {
                        required property int index
                        Layout.fillWidth: true
                        implicitWidth: 34
                        height: 30
                        radius: 8
                        color: root.isToday(index) ? "#8ab4f8" : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: root.dayNumber(index)
                            color: root.isToday(index) ? "#0b0d10"
                                : root.isCurrentMonth(index) ? "#e6e9ef" : "#555b66"
                            font.family: "Noto Sans"
                            font.pixelSize: 11
                            font.weight: root.isToday(index) ? Font.DemiBold : Font.Normal
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#303640"
            }

            Text {
                Layout.fillWidth: true
                text: Qt.formatDate(root.currentDate, "dddd, d MMMM yyyy")
                color: "#a6adc8"
                font.family: "Noto Sans"
                font.pixelSize: 11
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }
}
