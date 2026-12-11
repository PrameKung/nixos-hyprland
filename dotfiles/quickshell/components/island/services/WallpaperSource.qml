pragma Singleton

import QtQuick
import Quickshell.Io
import ".." as Island

QtObject {
    id: root

    signal applied()
    property var entries: []
    property string lastAppliedPath: ""
    property string errorMessage: ""
    readonly property bool applying: setter.running || paletteGenerator.running
    readonly property bool scanning: scanner.running

    function refresh(): void {
        if (scanning)
            return;
        if (!applying)
            errorMessage = "";
        entries = [];
        scanner.exec(["find", "-H", Island.Settings.wallpaperDirectory, "-type", "f", "-print0"]);
    }

    function apply(entry): void {
        if (!entry || applying)
            return;
        errorMessage = "";
        setter.exec(["awww", "img", "--transition-type", "fade",
            "--transition-duration", "1", "--transition-fps", "60", "--", entry.path]);
    }

    readonly property Process scanner: Process {
        stdout: StdioCollector { id: files }
        onExited: (code, status) => {
            if (code !== 0 || status !== 0) {
                root.errorMessage = "Could not read the wallpaper folder";
                return;
            }

            root.entries = files.text.split("\0")
                .filter(path => /\.(avif|bmp|gif|jpe?g|png|tiff?|webp)$/i.test(path))
                .map(path => ({
                    path: path,
                    name: path.slice(path.lastIndexOf("/") + 1),
                    url: "file://" + path.split("/").map(encodeURIComponent).join("/")
                }))
                .sort((first, second) => first.name.localeCompare(second.name)
                    || first.path.localeCompare(second.path));
        }
    }

    readonly property Process setter: Process {
        onExited: (code, status) => {
            if (code !== 0 || status !== 0) {
                root.errorMessage = "Could not apply wallpaper";
                return;
            }
            root.lastAppliedPath = command[command.length - 1];
            if (!Island.Settings.saveLockWallpaper(root.lastAppliedPath))
                root.errorMessage = "Wallpaper applied, but the lock-screen path could not be saved";
            paletteGenerator.exec(["wallust", "run", "--", root.lastAppliedPath]);
        }
    }

    readonly property Process paletteGenerator: Process {
        onExited: (code, status) => {
            if (code !== 0 || status !== 0) {
                root.errorMessage = root.errorMessage
                    ? "Wallpaper applied, but the lock-screen path and colors could not be updated"
                    : "Wallpaper applied, but color generation failed";
            } else if (!root.errorMessage) {
                root.applied();
            }
        }
    }
}
