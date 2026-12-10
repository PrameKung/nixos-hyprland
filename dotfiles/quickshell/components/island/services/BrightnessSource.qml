pragma Singleton

import QtQuick
import Quickshell.Io

QtObject {
    id: root

    property real level: -1
    property int pendingPercentage: -1

    function update(report: string): bool {
        const fields = report.trim().split(",");
        const current = Number(fields[2]);
        const maximum = Number(fields[4]);
        if (fields.length !== 5 || fields[1] !== "backlight"
            || !fields[2] || !Number.isInteger(current) || !Number.isInteger(maximum)
            || current < 0 || maximum <= 0 || current > maximum)
            return false;
        level = current / maximum;
        return true;
    }

    function refresh(): void {
        if (!command.running)
            command.exec(["brightnessctl", "--class", "backlight", "--machine-readable", "info"]);
    }

    function setLevel(value: real): void {
        if (level < 0)
            return;
        pendingPercentage = Math.round(value * 100);
        runPendingWrite();
    }

    function runPendingWrite(): void {
        if (command.running || pendingPercentage < 0)
            return;
        const percentage = pendingPercentage;
        pendingPercentage = -1;
        command.exec(["brightnessctl", "--class", "backlight", "--machine-readable",
            "set", percentage + "%"]);
    }

    readonly property Process command: Process {
        stdout: StdioCollector {
            onStreamFinished: root.update(text)
        }
        onExited: root.runPendingWrite()
    }
}
