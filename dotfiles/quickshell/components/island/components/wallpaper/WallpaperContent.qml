pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import Quickshell.Widgets
import "../../animations" as IslandAnimations
import "../search"
import "../../theme"
import "../../services" as Services

ColumnLayout {
    id: root

    signal dismissed()
    property bool keyboardFocusEnabled: true
    property int selectedIndex: 0
    property real carouselPosition: 0
    readonly property real carouselStride: WallpaperGeometry.thumbnailWidth + WallpaperGeometry.gap
    readonly property real carouselIndex: carouselPosition / carouselStride
    readonly property var results: {
        const words = search.text.toLowerCase().split(/\s+/).filter(Boolean);
        return Services.WallpaperSource.entries.filter(entry =>
            words.every(word => entry.name.toLowerCase().includes(word)));
    }
    readonly property var selected: results[selectedIndex] ?? null

    spacing: WallpaperGeometry.gap

    onResultsChanged: {
        slide.stop();
        const previous = search.text ? -1 : results.findIndex(entry =>
            entry.path === Services.WallpaperSource.lastAppliedPath);
        selectedIndex = previous >= 0 ? previous : search.text ? 0
            : Math.floor(Math.min(results.length, 2 * WallpaperGeometry.neighborsPerSide + 1) / 2);
        carouselPosition = selectedIndex * carouselStride;
    }
    onKeyboardFocusEnabledChanged: {
        if (keyboardFocusEnabled)
            search.forceActiveFocus();
    }

    function moveSelection(delta: int): void {
        const next = Math.max(0, Math.min(results.length - 1, selectedIndex + delta));
        if (next === selectedIndex)
            return;
        selectedIndex = next;
        slide.stop();
        slide.to = next * carouselStride;
        slide.start();
    }

    IslandAnimations.PresetTransition {
        id: slide
        target: root
        property: "carouselPosition"
    }

    Item {
        Layout.fillWidth: true
        Layout.minimumHeight: SearchGeometry.inputHeight
        Layout.maximumHeight: SearchGeometry.inputHeight
        Layout.leftMargin: WallpaperGeometry.textInset
        Layout.rightMargin: WallpaperGeometry.textInset

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: WallpaperGeometry.searchPadding
            anchors.rightMargin: WallpaperGeometry.searchPadding
            spacing: WallpaperGeometry.gap

            Image {
                Layout.preferredWidth: SearchGeometry.searchIconSize
                Layout.preferredHeight: SearchGeometry.searchIconSize
                source: "../../../../assets/icons/search muted.svg"
            }

            TextField {
                id: search
                Layout.fillWidth: true
                Layout.fillHeight: true
                focus: root.keyboardFocusEnabled
                padding: 0
                font: Typography.wallpaperSearch
                color: Colors.textPrimary
                placeholderTextColor: Colors.textMuted
                placeholderText: "Search wallpapers..."
                background: Item {}
                selectByMouse: true
                onAccepted: Services.WallpaperSource.apply(root.selected)
                Keys.onLeftPressed: event => {
                    event.accepted = !text;
                    if (event.accepted)
                        root.moveSelection(-1);
                }
                Keys.onRightPressed: event => {
                    event.accepted = !text;
                    if (event.accepted)
                        root.moveSelection(1);
                }
                Keys.onUpPressed: root.moveSelection(-1)
                Keys.onDownPressed: root.moveSelection(1)
                Keys.onTabPressed: root.moveSelection(1)
                Keys.onBacktabPressed: root.moveSelection(-1)
                Keys.onEscapePressed: root.dismissed()
                Component.onCompleted: {
                    if (root.keyboardFocusEnabled)
                        forceActiveFocus();
                }
            }
        }
    }

    Item {
        id: carousel
        readonly property int slotCount: 2 * WallpaperGeometry.neighborsPerSide + 2
        readonly property int firstIndex: Math.floor(root.carouselIndex) - WallpaperGeometry.neighborsPerSide
        property int wheelRemainder: 0

        Layout.fillWidth: true
        Layout.minimumHeight: WallpaperGeometry.thumbnailHeight
        Layout.maximumHeight: WallpaperGeometry.thumbnailHeight
        clip: true

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.NoButton
            onWheel: event => {
                const delta = event.angleDelta.y || event.angleDelta.x;
                const angle = carousel.wheelRemainder + delta;
                // One standard wheel notch is 120 angle units.
                const steps = Math.trunc(angle / 120);
                carousel.wheelRemainder = angle % 120;
                if (steps)
                    root.moveSelection(-steps);
            }
        }

        Repeater {
            model: carousel.slotCount
            delegate: Item {
                id: slot
                required property int index
                // Rotate the slots so an image keeps its delegate while it moves across the viewport.
                readonly property int entryIndex: carousel.firstIndex
                    + (index - carousel.firstIndex % carousel.slotCount + carousel.slotCount) % carousel.slotCount
                readonly property real offset: entryIndex - root.carouselIndex
                readonly property real distance: Math.abs(offset)
                readonly property var entry: root.results[entryIndex] ?? null
                width: WallpaperGeometry.thumbnailWidth
                height: WallpaperGeometry.thumbnailHeight
                x: (carousel.width - width) / 2 + entryIndex * root.carouselStride - root.carouselPosition

                Loader {
                    anchors.fill: parent
                    active: slot.entry !== null

                    sourceComponent: ClippingRectangle {
                        color: Colors.tileBg
                        radius: WallpaperGeometry.thumbnailRadius

                        Image {
                            anchors.fill: parent
                            source: slot.entry?.url ?? ""
                            sourceSize.width: width * Screen.devicePixelRatio
                            sourceSize.height: height * Screen.devicePixelRatio
                            asynchronous: true
                            fillMode: Image.PreserveAspectCrop
                        }

                        Rectangle {
                            anchors.fill: parent
                            color: Colors.wallpaperOverlay
                            opacity: slot.distance <= 1
                                ? slot.distance * Colors.wallpaperAdjacentOverlayOpacity
                                : Colors.wallpaperAdjacentOverlayOpacity + Math.min(1, slot.distance - 1)
                                    * (Colors.wallpaperOuterOverlayOpacity - Colors.wallpaperAdjacentOverlayOpacity)
                        }

                        TapHandler {
                            onTapped: Services.WallpaperSource.apply(slot.entry)
                        }
                    }
                }
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.minimumHeight: WallpaperGeometry.footerHeight
        Layout.maximumHeight: WallpaperGeometry.footerHeight
        Layout.leftMargin: WallpaperGeometry.textInset
        Layout.rightMargin: WallpaperGeometry.textInset
        spacing: WallpaperGeometry.gap

        Text {
            Layout.fillWidth: true
            color: Colors.textMuted
            font: Typography.wallpaperFooter
            text: Services.WallpaperSource.errorMessage || (root.selected?.name
                ?? (Services.WallpaperSource.scanning ? "Loading wallpapers…" : "No wallpapers found"))
            textFormat: Text.PlainText
            elide: Text.ElideRight
        }

        Text {
            color: Colors.textMuted
            font: Typography.wallpaperFooter
            text: Services.WallpaperSource.applying ? "Applying…"
                : root.selected ? (root.selectedIndex + 1) + "/" + root.results.length + "  ·  Enter to apply" : ""
        }
    }
}
