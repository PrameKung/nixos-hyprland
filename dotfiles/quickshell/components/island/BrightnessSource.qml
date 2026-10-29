import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root

    signal changed(int percentage)

    property bool refreshPending: false

    function refresh(): void {
        if (queryProcess.running) {
            refreshPending = true;
            return;
        }

        queryProcess.running = true;
    }

    IpcHandler {
        target: "brightness"

        function refresh(): void {
            root.refresh();
        }
    }

    Process {
        id: queryProcess

        command: ["brightnessctl", "--device", "amdgpu_bl2", "--machine-readable"]
        stdout: StdioCollector {
            id: output
        }

        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0) {
                const fields = output.text.trim().split(",");
                const percentage = Number.parseInt(fields[3] ?? "", 10);
                if (Number.isFinite(percentage))
                    root.changed(Math.max(0, Math.min(100, percentage)));
            }

            if (root.refreshPending) {
                root.refreshPending = false;
                Qt.callLater(root.refresh);
            }
        }
    }
}
