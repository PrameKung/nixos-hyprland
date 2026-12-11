pragma Singleton

import QtQuick
import Quickshell.Io

QtObject {
    id: root

    signal restored()
    property string query: ""
    property string errorMessage: ""
    property var entries: []
    readonly property var results: {
        if (query.trim() === ">clear")
            return [{ name: "Clear clipboard history", clearHistory: true }];
        const words = query.toLowerCase().split(/\s+/).filter(Boolean);
        return entries.filter(entry => words.every(word => entry.name.toLowerCase().includes(word)));
    }

    onQueryChanged: errorMessage = ""

    function refresh(): void {
        query = "";
        errorMessage = "";
        if (!listing.running && !wipe.running)
            listing.running = true;
    }

    function activate(entry): void {
        if (copy.running || wipe.running)
            return;
        errorMessage = "";
        if (entry.clearHistory) {
            if (!listing.running)
                wipe.running = true;
            return;
        }
        copy.command = ["sh", "-c", [
            'entry=$(mktemp) || exit 1',
            'trap \'rm -f -- "$entry"\' EXIT',
            'cliphist decode "$1" > "$entry" && wl-copy < "$entry"'
        ].join("\n"), "clipboard-restore", entry.id];
        copy.running = true;
    }

    readonly property Process listing: Process {
        command: ["cliphist", "list"]
        stdout: StdioCollector { id: historyOutput }
        onExited: (code, status) => {
            if (code !== 0 || status !== 0) {
                root.entries = [];
                root.errorMessage = "Could not load clipboard history";
                return;
            }

            const entries = [];
            for (const line of historyOutput.text.split("\n")) {
                const tab = line.indexOf("\t");
                const id = line.slice(0, tab);
                if (tab < 0 || !/^\d+$/.test(id))
                    continue;
                const preview = line.slice(tab + 1);
                const binary = /^\[\[ binary data (.+) \]\]$/.exec(preview);
                const image = binary && / (\w+) \d+x\d+$/.exec(binary[1]);
                entries.push({
                    id: id,
                    name: binary ? binary[1] : preview,
                    image: image ? image[1].toLowerCase() : ""
                });
            }
            root.entries = entries;
        }
    }

    readonly property Process copy: Process {
        onExited: (code, status) => {
            if (code === 0 && status === 0)
                root.restored();
            else
                root.errorMessage = "Could not restore clipboard entry";
        }
    }

    readonly property Process wipe: Process {
        command: ["cliphist", "wipe"]
        onExited: (code, status) => {
            if (code === 0 && status === 0) {
                root.entries = [];
                if (root.query.trim() === ">clear")
                    root.query = "";
            } else {
                root.errorMessage = "Could not clear clipboard history";
            }
        }
    }
}
