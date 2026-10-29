import "../templates" as Templates
import "../theme" as Theme

Templates.StandardTemplate {
    property var targetScreen: null
    property var eventData: ({})

    readonly property var payload: eventData?.payload ?? ({})
    readonly property int percentage: Number.isFinite(payload.percentage)
        ? Math.max(0, Math.min(100, Math.round(payload.percentage)))
        : 0
    readonly property url brightnessIcon: percentage < 34
        ? "../../../assets/icons/sun-dim.svg"
        : percentage < 67
        ? "../../../assets/icons/sun-medium.svg"
        : "../../../assets/icons/sun.svg"

    templateWidth: 180
    leftIconSource: brightnessIcon
    compactIconSource: brightnessIcon
    primaryText: `Brightness ${percentage}%`
    primaryTextColor: Theme.Colors.foreground
    leftIconColor: Theme.Colors.foreground
}
