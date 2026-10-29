import QtQuick
import "../templates" as Templates
import "../theme" as Theme

Templates.StandardTemplate {
    property var targetScreen: null
    property var eventData: ({})

    readonly property var payload: eventData?.payload ?? ({})
    readonly property int percentage: Number.isFinite(payload.percentage)
        ? Math.max(0, Math.min(100, Math.round(payload.percentage)))
        : 0
    readonly property bool charging: payload.charging === true
    readonly property bool critical: payload.critical === true || percentage <= 10
    readonly property color statusColor: charging ? Theme.Colors.green
        : critical ? Theme.Colors.red
        : percentage <= 20 ? Theme.Colors.orange
        : Theme.Colors.yellow

    templateWidth: 170
    leftIconSource: "../../../assets/icons/zap.svg"
    compactIconSource: "../../../assets/icons/battery.svg"
    primaryText: charging
        ? `Charging ${percentage}%`
        : `Battery ${percentage}%`
    primaryTextColor: statusColor
    leftIconColor: statusColor
}
