import QtQuick
import Quickshell

Scope {
    id: root

    property string defaultPreset: "clock"
    property int defaultDuration: 1500
    property int queueLimit: 20
    property int visibleLimit: 2

    property var defaultEvent: createDefaultEvent()
    property var activeEvents: []
    property var pendingEvents: []

    readonly property int effectiveVisibleLimit: Math.max(1, Math.min(2, visibleLimit))
    readonly property bool transientActive: activeEvents.length > 0
    readonly property var primaryTransientEvent: activeEvents.find(eventData =>
        eventData._slot === "primary") ?? null
    readonly property var secondaryEvent: activeEvents.find(eventData =>
        eventData._slot === "secondary") ?? null
    readonly property var primaryEvent: primaryTransientEvent ?? defaultEvent
    readonly property var activeEvent: primaryEvent
    readonly property int eventCount: activeEvents.length + pendingEvents.length

    property int nextSequence: 0

    function createDefaultEvent() {
        return {
            preset: defaultPreset,
            duration: 0,
            priority: 0,
            dedupeKey: "",
            payload: ({})
        };
    }

    function normalizeEvent(eventData) {
        const source = eventData && typeof eventData === "object"
            ? eventData
            : ({});
        const preset = typeof source.preset === "string" && source.preset.length > 0
            ? source.preset
            : defaultPreset;
        const duration = Number.isFinite(source.duration)
            ? Math.max(1, Math.trunc(source.duration))
            : Math.max(1, defaultDuration);
        const priority = Number.isFinite(source.priority)
            ? Math.trunc(source.priority)
            : 0;
        const dedupeKey = typeof source.dedupeKey === "string"
                && source.dedupeKey.length > 0
            ? source.dedupeKey
            : `preset:${preset}`;
        const payload = source.payload && typeof source.payload === "object"
            ? source.payload
            : ({});
        const presentation = source.presentation === "compact"
            ? "compact"
            : "auto";
        const persistent = source.persistent === true;

        return {
            preset,
            duration,
            priority,
            dedupeKey,
            payload,
            presentation,
            persistent,
            _sequence: nextSequence++,
            _expiresAt: 0,
            _slot: ""
        };
    }

    function copyEvent(eventData, expiresAt, slot) {
        return {
            preset: eventData.preset,
            duration: eventData.duration,
            priority: eventData.priority,
            dedupeKey: eventData.dedupeKey,
            payload: eventData.payload,
            presentation: eventData.presentation,
            persistent: eventData.persistent,
            _sequence: eventData._sequence,
            _expiresAt: expiresAt,
            _slot: slot
        };
    }

    function compareEvents(left, right) {
        if (left.priority !== right.priority)
            return right.priority - left.priority;

        return left._sequence - right._sequence;
    }

    function limitCandidates(eventList) {
        const persistentEvents = eventList.filter(eventData =>
            eventData.persistent);
        const transientEvents = eventList.filter(eventData =>
            !eventData.persistent);

        transientEvents.sort(compareEvents);
        return persistentEvents.concat(transientEvents.slice(
            0, Math.max(0, queueLimit)));
    }

    function scheduleExpiry(): void {
        expiryTimer.stop();

        if (activeEvents.length === 0)
            return;

        const expiringEvents = activeEvents.filter(eventData =>
            !eventData.persistent && eventData._expiresAt > 0);
        if (expiringEvents.length === 0)
            return;

        const now = Date.now();
        const nextExpiry = Math.min(...expiringEvents.map(eventData =>
            eventData._expiresAt));
        expiryTimer.interval = Math.max(1, Math.ceil(nextExpiry - now));
        expiryTimer.start();
    }

    function rebalance(eventList): void {
        const now = Date.now();
        let candidates = eventList.filter(eventData =>
            eventData.persistent
            || eventData._expiresAt === 0
            || eventData._expiresAt > now);
        candidates = limitCandidates(candidates);
        candidates.sort(compareEvents);

        const nextActive = [];
        const selectedEvents = [];
        const primaryCandidate = candidates.find(eventData =>
            eventData.presentation !== "compact") ?? null;

        if (primaryCandidate !== null) {
            selectedEvents.push({
                eventData: primaryCandidate,
                slot: "primary"
            });
        }

        if (effectiveVisibleLimit > selectedEvents.length) {
            const secondaryCandidate = candidates.find(eventData =>
                eventData !== primaryCandidate) ?? null;
            if (secondaryCandidate !== null) {
                selectedEvents.push({
                    eventData: secondaryCandidate,
                    slot: "secondary"
                });
            }
        }

        for (const selected of selectedEvents) {
            const eventData = selected.eventData;
            const expiresAt = eventData.persistent
                ? -1
                : eventData._expiresAt > now
                ? eventData._expiresAt
                : now + eventData.duration;
            nextActive.push(copyEvent(eventData, expiresAt, selected.slot));
        }

        const nextPending = candidates
            .filter(eventData => !selectedEvents.some(selected =>
                selected.eventData === eventData))
            .map(eventData => copyEvent(eventData, 0, ""));

        activeEvents = nextActive;
        pendingEvents = nextPending;
        scheduleExpiry();
    }

    function enqueue(eventData): void {
        const normalizedEvent = normalizeEvent(eventData);
        const candidates = activeEvents.concat(pendingEvents);
        const existingIndex = candidates.findIndex(candidate =>
            candidate.dedupeKey === normalizedEvent.dedupeKey);

        if (existingIndex !== -1) {
            normalizedEvent._sequence = candidates[existingIndex]._sequence;
            candidates.splice(existingIndex, 1);
        }

        candidates.push(normalizedEvent);
        rebalance(candidates);
    }

    function remove(dedupeKey: string): void {
        if (typeof dedupeKey !== "string" || dedupeKey.length === 0)
            return;

        rebalance(activeEvents.concat(pendingEvents).filter(eventData =>
            eventData.dedupeKey !== dedupeKey));
    }

    function advance(): void {
        rebalance(activeEvents.concat(pendingEvents));
    }

    function reset(): void {
        expiryTimer.stop();
        activeEvents = [];
        pendingEvents = [];
    }

    onDefaultPresetChanged: {
        defaultEvent = createDefaultEvent();
    }

    onQueueLimitChanged: rebalance(activeEvents.concat(pendingEvents))
    onVisibleLimitChanged: rebalance(activeEvents.concat(pendingEvents))

    Timer {
        id: expiryTimer

        repeat: false
        onTriggered: root.advance()
    }
}
