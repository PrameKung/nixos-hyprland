import QtQuick
import Quickshell
import "components/island/core" as IslandCore

ShellRoot {
    id: root

    readonly property var longPayloadEvent: ({
        preset: "workspace",
        duration: 1000,
        priority: 10,
        dedupeKey: "long-payload:test",
        payload: {
            workspaceName: "W".repeat(10000)
        }
    })

    function assertTrue(condition, message) {
        if (!condition)
            throw new Error(message);
    }

    function eventCountFor(dedupeKey) {
        return controller.activeEvents.concat(controller.pendingEvents)
            .filter(eventData => eventData.dedupeKey === dedupeKey).length;
    }

    function enqueue(preset, priority, dedupeKey, payload, options) {
        const settings = options ?? ({});
        controller.enqueue({
            preset,
            duration: settings.duration ?? 1000,
            priority,
            dedupeKey,
            presentation: settings.presentation ?? "auto",
            persistent: settings.persistent ?? false,
            payload: payload ?? ({})
        });
    }

    Component.onCompleted: {
        assertTrue(controller.primaryEvent.preset === "clock",
            "Clock must be the default preset");

        enqueue("battery", 15, "battery:test", { percentage: 50 }, {
            presentation: "compact",
            persistent: true
        });
        assertTrue(controller.primaryEvent.preset === "clock",
            "A compact-only event must not replace Clock");
        assertTrue(controller.secondaryEvent?.dedupeKey === "battery:test",
            "Persistent Battery must use the secondary slot");

        enqueue("workspace", 10, "workspace:test", { workspaceId: 2 });
        enqueue("volume", 20, "volume:test", { percentage: 30 });
        assertTrue(controller.primaryEvent.dedupeKey === "volume:test",
            "The highest-priority transient must be primary");
        assertTrue(controller.secondaryEvent?.dedupeKey === "battery:test",
            "Persistent Battery must remain visible during a transient");

        const volumeSequence = controller.primaryEvent._sequence;
        enqueue("volume", 20, "volume:test", { percentage: 55 });
        assertTrue(eventCountFor("volume:test") === 1,
            "Dedupe must replace an event instead of growing the queue");
        assertTrue(controller.primaryEvent._sequence === volumeSequence,
            "Dedupe must preserve FIFO order for equal priorities");
        assertTrue(controller.primaryEvent.payload.percentage === 55,
            "Dedupe must apply the newest payload");

        enqueue("workspace", 5, "low:test", { workspaceId: 3 });
        assertTrue(eventCountFor("low:test") === 0,
            "Queue overflow must drop the lowest-priority transient");
        assertTrue(eventCountFor("battery:test") === 1,
            "Queue overflow must not drop persistent state");

        controller.queueLimit = 1;
        assertTrue(eventCountFor("workspace:test") === 0,
            "Reducing queueLimit must trim existing transient events");
        assertTrue(eventCountFor("volume:test") === 1,
            "Reducing queueLimit must retain the highest priority");

        controller.reset();
        controller.queueLimit = 20;
        for (let index = 0; index < 100; index++) {
            enqueue("workspace", index, `burst:${index}`, {
                workspaceId: index
            });
        }
        assertTrue(controller.eventCount === 20,
            "A burst must remain bounded by queueLimit");
        assertTrue(eventCountFor("burst:99") === 1,
            "A burst must retain its highest-priority event");
        assertTrue(eventCountFor("burst:0") === 0,
            "A burst must discard its lowest-priority event");

        controller.reset();
        assertTrue(controller.primaryEvent.preset === "clock",
            "Reset must fall back to Clock");
        enqueue("workspace", 10, "expiry:test", {}, { duration: 20 });
        expiryCheck.start();
    }

    IslandCore.PresetController {
        id: controller

        queueLimit: 2
        visibleLimit: 2
    }

    IslandCore.PresetSurface {
        id: longPayloadSurface

        targetScreen: null
        activeEvent: root.longPayloadEvent
    }

    Timer {
        id: expiryCheck

        interval: 80
        repeat: false
        onTriggered: {
            root.assertTrue(controller.primaryEvent.preset === "clock",
                "An expired queue must fall back to Clock");
            root.assertTrue(longPayloadSurface.implicitWidth === 160,
                "A long payload must not grow the preset beyond its width contract");
            root.assertTrue(longPayloadSurface.implicitHeight === 36,
                "A long payload must not grow the collapsed preset height");
            console.log("QUEUE_POLICY_TEST_PASS");
            Qt.quit();
        }
    }
}
