pragma Singleton
import QtQuick
import Quickshell

QtObject {
    property string query: ""
    readonly property var results: {
        const words = query.trim().toLowerCase().split(/\s+/).filter(Boolean);
        return [...DesktopEntries.applications.values].filter(entry => {
            const text = [entry.name, entry.genericName, entry.comment,
                ...(entry.keywords || [])].join(" ").toLowerCase();
            return words.every(word => text.includes(word));
        }).sort((a, b) => a.name.localeCompare(b.name));
    }

    function launch(index: int): bool {
        if (index < 0 || index >= results.length)
            return false;
        results[index].execute();
        return true;
    }
}
