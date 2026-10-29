import QtQuick
import QtQuick.Layouts
import Quickshell

PanelWindow {
    id: root

    required property var notificationController

    implicitHeight: 36
    exclusiveZone: 36
    focusable: false
    color: "#15181d"

    anchors {
        top: true
        right: true
        left: true
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 14
        spacing: 12

        Workspaces {
            screen: root.screen
        }

        Item {
            Layout.fillWidth: true
        }

        Clock {}

        Network {}

        Audio {}

        Notifications {
            controller: root.notificationController
        }

        Tray {}

        Battery {}

        Power {}
    }
}
