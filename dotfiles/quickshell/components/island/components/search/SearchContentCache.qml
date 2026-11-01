pragma ComponentBehavior: Bound
import QtQuick

// One lazy search instance per screen, independent of short-lived presets.
Item {
    id: root
    visible: false

    property bool keyboardFocusEnabled: true
    readonly property Item contentItem: contentLoader.item
    property Item host: null
    property bool initialized: false
    property real retainedWidth: 0
    property real retainedHeight: 0
    signal dismissed()

    function attach(target: Item): void {
        host = target;
        initialized = true;
        // A style switch can replace the host without changing active=true.
        Qt.callLater(root.prepareContent);
    }

    function prepareContent(): void {
        if (host && contentLoader.item)
            contentLoader.item.prepareOpen();
    }

    function detach(target: Item): void {
        // A previous style/preset can finish unloading after its replacement.
        if (host !== target)
            return;
        retainedWidth = contentLoader.width;
        retainedHeight = contentLoader.height;
        host = null;
    }

    Loader {
        id: contentLoader
        parent: root.host ?? root
        active: root.initialized
        visible: root.host !== null
        enabled: visible
        width: root.host ? root.host.width : root.retainedWidth
        height: root.host ? root.host.height : root.retainedHeight
        sourceComponent: Component {
            SearchContent {
                active: root.host !== null
                keyboardFocusEnabled: root.keyboardFocusEnabled
                onDismissed: root.dismissed()
            }
        }
    }
}
