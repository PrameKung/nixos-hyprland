pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../components"
import "../components/wallpaper"
import "../services" as Services

Preset {
    id: root

    wantsKeyboardFocus: effectiveState === "expanded"
    expandedSize: Qt.size(WallpaperGeometry.panelWidth, WallpaperGeometry.panelHeight)
    expandedSideInset: WallpaperGeometry.sideInset

    expandedContent: Component {
        WallpaperContent {
            keyboardFocusEnabled: !root.targetScreen || root.targetScreen.name === Quickshell.screens[0]?.name
            onDismissed: root.dismissRequested()

            Connections {
                target: Services.WallpaperSource
                function onApplied() { root.dismissRequested(); }
            }
        }
    }
}
