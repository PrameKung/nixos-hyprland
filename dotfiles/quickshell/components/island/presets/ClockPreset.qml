import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import "../templates" as Templates
import "../theme" as Theme

// No expandedContent: this remains a compact-only preset while sharing the
// optional expanded-template contract used by other presets.
// TODO(live-status): Add optional expanded content for screen sharing,
// screen recording, and active music playback indicators.
Templates.StandardTemplate {
    property var targetScreen: null
    property var eventData: ({})
    readonly property var payload: eventData?.payload ?? ({})
    // Portal screencasts are exposed as PipeWire Video/Source nodes. Both
    // sharing and recording intentionally use the same red dot.
    readonly property bool portalScreenCaptureActive:
        Pipewire.ready && Pipewire.nodes.values.some(isPortalScreenCapture)
    readonly property bool screenSharing: payload.screenSharing === true
        || portalScreenCaptureActive
    readonly property bool screenRecording: payload.screenRecording === true
    readonly property bool hasScreenActivity: screenSharing || screenRecording
    // MPRIS aggregates every connected player, including compatible browser
    // tabs and desktop media apps.
    readonly property bool musicPlaying: Mpris.players.values.some(player =>
        player.isPlaying)

    function isPortalScreenCapture(node): bool {
        const properties = node.properties ?? ({});
        const mediaClass = String(properties["media.class"] ?? "");
        const streamName = String(properties["media.name"] ?? "").toLowerCase();
        const nodeName = String(properties["node.name"] ?? node.name ?? "")
            .toLowerCase();
        const appName = String(properties["application.name"] ?? "")
            .toLowerCase();
        const isPortalStream = nodeName.includes("xdg-desktop-portal")
            || streamName.includes("xdpw-stream")
            || appName.includes("xdg-desktop-portal");

        return mediaClass === "Video/Source" && isPortalStream;
    }

    templateWidth: 140
    // Both live-status icons occupy the left slot. Screen activity takes
    // priority over music and swaps the bars for the red dot.
    leftIconSource: hasScreenActivity
        ? "../../../assets/icons/dot.svg"
        : musicPlaying
        ? "../../../assets/icons/music-bars.svg"
        : ""
    leftIconColor: hasScreenActivity ? Theme.Colors.red : Theme.Colors.icon
    leftIconAnimation: hasScreenActivity ? "beeping" : "music-wave"
    animatePrimaryTextPosition: true
    primaryText: Qt.formatDateTime(clock.date, "hh:mm AP")

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    PwObjectTracker {
        objects: Pipewire.nodes.values
    }
}
