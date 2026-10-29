pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

PanelWindow {
    id: root

    required property var notifications
    required property var timeoutFor
    required property var targetScreen

    signal timedOut(var notification)
    signal dismissRequested(var notification)
    signal actionRequested(var notification, var action)
    signal notificationClosed(var notification)

    screen: targetScreen
    visible: notifications.length > 0
    implicitWidth: 380
    implicitHeight: popupColumn.implicitHeight
    color: "transparent"
    aboveWindows: true
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        right: true
    }

    margins {
        top: 48
        right: 16
    }

    Column {
        id: popupColumn

        width: parent.width
        spacing: 8

        Repeater {
            model: root.notifications.slice().reverse()

            delegate: NotificationCard {
                id: popupCard

                required property var modelData

                width: popupColumn.width
                notification: modelData
                onDismissRequested: root.dismissRequested(modelData)
                onActionRequested: action => root.actionRequested(modelData, action)

                Timer {
                    interval: root.timeoutFor(popupCard.modelData)
                    running: true
                    repeat: false
                    onTriggered: root.timedOut(popupCard.modelData)
                }

                Connections {
                    target: popupCard.modelData
                    function onClosed(reason): void {
                        root.notificationClosed(popupCard.modelData);
                    }
                }
            }
        }
    }
}
