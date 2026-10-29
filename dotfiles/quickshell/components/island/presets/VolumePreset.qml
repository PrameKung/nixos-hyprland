import "../templates" as Templates
import "../theme" as Theme

Templates.StandardTemplate {
    property var targetScreen: null
    property var eventData: ({})

    readonly property var payload: eventData?.payload ?? ({})
    readonly property int percentage: Number.isFinite(payload.percentage)
        ? Math.max(0, Math.round(payload.percentage))
        : 0
    readonly property bool muted: payload.muted === true
    readonly property url volumeIcon: {
        if (muted)
            return "../../../assets/icons/volume-x.svg";
        if (percentage === 0)
            return "../../../assets/icons/volume.svg";
        if (percentage < 50)
            return "../../../assets/icons/volume-1.svg";
        return "../../../assets/icons/volume-2.svg";
    }

    templateWidth: 160
    leftIconSource: volumeIcon
    compactIconSource: volumeIcon
    primaryText: muted ? "Muted" : `Volume ${percentage}%`
    primaryTextColor: muted ? Theme.Colors.red : Theme.Colors.foreground
    leftIconColor: muted ? Theme.Colors.red : Theme.Colors.foreground
}
