pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import QtQuick.Controls.Basic
import Quickshell
import "../../theme"
import "../../services" as Services

ColumnLayout {
    id: root
    signal dismissed()
    property bool clipboard: false
    readonly property var source: clipboard ? Services.ClipboardHistory : Services.ApplicationSearch
    property bool active: true
    property bool keyboardFocusEnabled: true
    readonly property bool hasResults: results.count > 0
    spacing: 0
    function prepareOpen(): void {
        if (!active)
            return;
        resetSelection();
        search.deselect();
        search.cursorPosition = 0;
        focusInput();
    }
    function focusInput(): void {
        if (active && keyboardFocusEnabled)
            search.forceActiveFocus();
    }
    onActiveChanged: {
        if (active)
            Qt.callLater(root.prepareOpen);
        else if (search)
            search.focus = false;
    }
    onKeyboardFocusEnabledChanged: {
        if (active && keyboardFocusEnabled)
            Qt.callLater(root.focusInput);
        else if (search)
            search.focus = false;
    }
    Component.onCompleted: Qt.callLater(root.prepareOpen)
    function resetSelection(): void {
        results.cancelFlick();
        // Recreate the highlight at the first result without sliding it in.
        results.currentIndex = -1;
        results.positionViewAtBeginning();
        if (results.count > 0)
            results.currentIndex = 0;
    }
    function selectAtPointer(x: real, y: real): void {
        const index = results.indexAt(x + results.contentX, y + results.contentY);
        if (index >= 0)
            results.currentIndex = index;
    }
    function launch(): void {
        if (root.clipboard) {
            if (results.currentItem)
                Services.ClipboardHistory.activate(results.currentItem.entry);
        } else if (Services.ApplicationSearch.launch(results.currentIndex))
            root.dismissed();
    }
    function moveSelection(delta: int): void {
        if (!results.count) return;
        results.currentIndex = Math.max(0, Math.min(results.count - 1,
            results.currentIndex + delta));
    }
    Connections {
        target: root.clipboard && root.active ? Services.ClipboardHistory : null
        function onRestored() { root.dismissed(); }
    }
    RowLayout {
        Layout.alignment: Qt.AlignTop
        Layout.fillWidth: true
        Layout.fillHeight: false
        Layout.preferredHeight: SearchGeometry.inputHeight
        Layout.maximumHeight: SearchGeometry.inputHeight
        Layout.minimumHeight: SearchGeometry.inputHeight
        spacing: SearchGeometry.contentGap
        Image {
            Layout.preferredWidth: SearchGeometry.searchIconSize
            Layout.preferredHeight: SearchGeometry.searchIconSize
            source: "../../../../assets/icons/search 1.svg"
            fillMode: Image.PreserveAspectFit
            layer.enabled: true
            layer.effect: MultiEffect { colorization: 1; colorizationColor: Colors.iconMuted }
        }
        TextField {
            id: search
            Layout.fillWidth: true
            Layout.fillHeight: true
            padding: 0
            font: Typography.searchInput
            color: Colors.textPrimary
            placeholderText: root.clipboard ? "Search clipboard history..." : "Search apps and commands..."
            placeholderTextColor: Colors.textMuted
            background: Item {}
            selectByMouse: true
            text: root.source.query
            onTextEdited: root.source.query = text
            onAccepted: root.launch()
            Keys.onDownPressed: root.moveSelection(1)
            Keys.onUpPressed: root.moveSelection(-1)
            Keys.onEscapePressed: root.dismissed()
            Keys.onTabPressed: root.moveSelection(1)
            Keys.onBacktabPressed: root.moveSelection(-1)
        }
    }
    Item {
        Layout.fillHeight: false
        Layout.minimumHeight: SearchGeometry.dividerGap
        Layout.preferredHeight: SearchGeometry.dividerGap
        Layout.maximumHeight: SearchGeometry.dividerGap
    }
    Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: false
        Layout.minimumHeight: SearchGeometry.dividerHeight
        Layout.preferredHeight: SearchGeometry.dividerHeight
        Layout.maximumHeight: SearchGeometry.dividerHeight
        color: Colors.divider
    }
    Item {
        Layout.minimumHeight: SearchGeometry.resultsGap
        Layout.maximumHeight: SearchGeometry.resultsGap
    }
    ListView {
        id: results
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: 0
        clip: true
        spacing: SearchGeometry.rowGap
        Text {
            parent: results
            visible: !root.hasResults || (root.clipboard && !!Services.ClipboardHistory.errorMessage)
            z: 3
            Rectangle {
                anchors.fill: parent
                z: -1
                color: Colors.islandBg
            }
            width: results.width
            height: SearchGeometry.rowHeight
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: root.clipboard && Services.ClipboardHistory.errorMessage
                ? Services.ClipboardHistory.errorMessage : "No results"
            font: Typography.searchInput
            color: Colors.textMuted
        }
        model: ScriptModel {
            values: root.source.results
            // Reset after ListView has consumed the new model, including
            // replacements that leave the number of results unchanged.
            onValuesChanged: Qt.callLater(root.resetSelection)
        }
        currentIndex: -1
        highlight: Rectangle {
            radius: SearchGeometry.rowRadius
            color: Colors.tileHoverBg
        }
        highlightFollowsCurrentItem: true
        highlightMoveVelocity: -1
        highlightMoveDuration: Geometry.selectionMoveDuration
        boundsBehavior: Flickable.StopAtBounds
        onCountChanged: root.resetSelection()
        Component.onCompleted: Qt.callLater(root.resetSelection)
        // Observe motion in viewport coordinates, so rows scrolling beneath
        // a stationary pointer cannot replace the keyboard selection.
        MouseArea {
            parent: results
            anchors.fill: parent
            z: 2
            acceptedButtons: Qt.NoButton
            hoverEnabled: true
            onPositionChanged: mouse => root.selectAtPointer(mouse.x, mouse.y)
        }
        delegate: SearchResult {
            required property var modelData
            required property int index
            width: results.width
            entry: modelData
            clipboard: root.clipboard
            previewEnabled: root.active
            onActivated: {
                results.currentIndex = index;
                root.launch();
            }
        }
    }
}
