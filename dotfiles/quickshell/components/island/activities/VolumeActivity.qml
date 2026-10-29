import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Scope {
    id: root

    required property var screen

    property bool activityEnabled: true
    property int eventDuration: 1000
    property int eventPriority: 20

    signal triggered(var eventData)

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var audio: sink?.audio ?? null
    readonly property bool available: audio !== null

    property real lastVolume: -1
    property bool lastMuted: false
    property bool trackingReady: false

    function syncState(): void {
        if (!available) {
            lastVolume = -1;
            lastMuted = false;
            trackingReady = false;
            return;
        }

        lastVolume = audio.volume ?? 0;
        lastMuted = audio.muted ?? false;
        trackingReady = true;
    }

    function emitVolumeEvent(): void {
        if (!available) {
            syncState();
            return;
        }

        const volume = audio.volume ?? 0;
        const muted = audio.muted ?? false;

        if (!trackingReady) {
            syncState();
            return;
        }

        if (Math.abs(volume - lastVolume) < 0.001 && muted === lastMuted)
            return;

        lastVolume = volume;
        lastMuted = muted;

        if (!activityEnabled)
            return;

        const percentage = Math.max(0, Math.round(volume * 100));
        const screenName = screen?.name ?? "unknown";

        triggered({
            preset: "volume",
            duration: eventDuration,
            priority: eventPriority,
            dedupeKey: `volume:${screenName}`,
            payload: {
                percentage,
                muted
            }
        });
    }

    Component.onCompleted: syncState()
    onAudioChanged: syncState()

    PwObjectTracker {
        objects: root.sink ? [root.sink] : []
    }

    Connections {
        target: root.audio

        function onVolumeChanged(): void {
            root.emitVolumeEvent();
        }

        function onMutedChanged(): void {
            root.emitVolumeEvent();
        }
    }
}
