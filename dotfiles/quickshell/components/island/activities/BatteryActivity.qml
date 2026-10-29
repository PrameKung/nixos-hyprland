import QtQuick
import Quickshell
import Quickshell.Services.UPower

Scope {
    id: root

    required property var screen

    property bool activityEnabled: true
    property bool showCompact: true
    property int chargingDuration: 2500
    property int chargingPriority: 30

    signal triggered(var eventData)

    readonly property var battery: UPower.displayDevice
    readonly property bool available: battery?.ready
        && battery?.isPresent
        && battery?.isLaptopBattery
    readonly property int percentage: available
        ? Math.max(0, Math.min(100, Math.round(battery.percentage * 100)))
        : 0
    readonly property bool charging: battery?.state === UPowerDeviceState.Charging
        || battery?.state === UPowerDeviceState.PendingCharge
    property bool trackingReady: false
    property bool componentReady: false
    property bool lastCharging: false

    function syncState(): void {
        if (!available) {
            trackingReady = false;
            lastCharging = false;
            return;
        }

        lastCharging = charging;
        trackingReady = true;
    }

    function emitBatteryEvent(duration: int, priority: int,
            presentation: string, persistent: bool): void {
        if (!activityEnabled)
            return;

        const critical = percentage <= 10;
        const screenName = screen?.name ?? "unknown";
        triggered({
            preset: "battery",
            duration,
            priority,
            presentation,
            persistent,
            dedupeKey: `battery:${screenName}`,
            payload: {
                percentage,
                charging,
                critical
            }
        });
    }

    function emitCompactState(): void {
        if (!activityEnabled || !showCompact || !available || charging)
            return;

        emitBatteryEvent(0, 15, "compact", true);
    }

    function handleChargingChanged(): void {
        if (!available || !trackingReady) {
            syncState();
            return;
        }

        if (charging === lastCharging)
            return;

        lastCharging = charging;

        if (charging) {
            emitBatteryEvent(chargingDuration, chargingPriority, "auto", false);
            return;
        }

        emitCompactState();
    }

    Component.onCompleted: {
        componentReady = true;
        syncState();
        emitCompactState();
    }

    onAvailableChanged: {
        if (!componentReady)
            return;

        syncState();
        emitCompactState();
    }
    onChargingChanged: handleChargingChanged()
}
