pragma ComponentBehavior: Bound
import QtQuick
import "../components"
import "../components/search"
import "../theme"
import "../services" as Services

Preset {
    id: root
    required property SearchContentCache contentCache
    readonly property bool clipboard: contentCache.clipboard
    wantsKeyboardFocus: effectiveState === "expanded"
    normalSize: Qt.size(140, 36)
    expandedSize: Qt.size(480, SearchGeometry.contentHeight(root.clipboard
        ? Services.ClipboardHistory.results : Services.ApplicationSearch.results)
        + 2 * Geometry.pillExpandedContentInset)
    leftIcon: Component {
        Image {
            source: "../../../assets/icons/search 1.svg"
            fillMode: Image.PreserveAspectFit
        }
    }
    normalContent: Component {
        Text {
            text: root.clipboard ? "Clipboard" : "Search"
            font: Typography.primaryLabel
            color: Colors.textPrimary
            textFormat: Text.PlainText
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
    }
    expandedContent: Component {
        Item {
            id: searchHost
            implicitWidth: root.expandedSize.width - 2 * Geometry.pillExpandedContentInset
            Component.onCompleted: root.contentCache?.attach(searchHost)
            Component.onDestruction: root.contentCache?.detach(searchHost)
            Connections {
                target: root.contentCache
                function onDismissed() {
                    if (root.contentCache.host === searchHost)
                        root.dismissRequested();
                }
            }
        }
    }
    TapHandler {
        enabled: root.effectiveState !== "expanded" && root.expandedEnabled
        onTapped: {
            if (root.clipboard)
                Services.ClipboardHistory.refresh();
            else
                Services.ApplicationSearch.query = "";
            root.stateRequested("expanded");
        }
    }
}
