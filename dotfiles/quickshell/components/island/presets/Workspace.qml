pragma ComponentBehavior: Bound

import QtQuick
import "../components"
import "../services" as Services
import "../theme"

Preset {
    id: root
    normalSize: Qt.size(180, 36)

    // Figma 14:529: centered normal label, no icons or expanded state.
    readonly property var workspace: Services.WorkspaceSource.workspaceFor(targetScreen)
    readonly property string label: !workspace ? "Workspace"
        : "Workspace " + (workspace.id > 0 ? workspace.id : workspace.name)

    normalContent: Component {
        FadingText {
            value: root.label
            animateChanges: false
            textFormat: Text.PlainText
            font: Typography.compactLabel
            color: Colors.textPrimary
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            wrapMode: Text.NoWrap
            elide: Text.ElideRight
        }
    }
}
