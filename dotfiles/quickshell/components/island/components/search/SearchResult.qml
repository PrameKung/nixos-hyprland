pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import "../../theme"

Item {
    id: root
    required property var entry
    signal activated()
    property bool clipboard: false
    property bool previewEnabled: true
    readonly property bool hasPreview: clipboard && !!entry.image
    implicitHeight: hasPreview ? SearchGeometry.imageRowHeight : SearchGeometry.rowHeight

    RowLayout {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: SearchGeometry.rowPadding
        anchors.rightMargin: SearchGeometry.rowPadding
        height: SearchGeometry.rowHeight
        spacing: SearchGeometry.contentGap
        ClippingRectangle {
            id: iconMask
            visible: !root.clipboard
            Layout.preferredWidth: SearchGeometry.iconSize
            Layout.preferredHeight: SearchGeometry.iconSize
            radius: SearchGeometry.iconRadius
            color: "transparent"
            Image {
                anchors.fill: parent
                source: root.clipboard ? "" : Quickshell.iconPath(root.entry.icon, "application-x-executable")
                sourceSize.width: SearchGeometry.iconSize
                sourceSize.height: SearchGeometry.iconSize
                fillMode: Image.PreserveAspectFit
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            Text {
                Layout.fillWidth: true
                text: root.entry.name
                textFormat: Text.PlainText
                font: Typography.resultPrimary
                color: Colors.textPrimary
                elide: Text.ElideRight
            }
            Text {
                Layout.fillWidth: true
                visible: !root.clipboard
                text: root.entry.genericName || root.entry.comment || ""
                textFormat: Text.PlainText
                font: Typography.resultSecondary
                color: Colors.textMuted
                elide: Text.ElideRight
            }
        }
    }
    Loader {
        active: root.hasPreview && root.previewEnabled
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.leftMargin: SearchGeometry.rowPadding
        anchors.rightMargin: SearchGeometry.rowPadding
        anchors.topMargin: SearchGeometry.rowHeight
        height: SearchGeometry.imagePreviewHeight

        sourceComponent: Item {
            clip: true

            Image {
                id: preview
                anchors.fill: parent
                sourceSize.width: width
                sourceSize.height: height
                asynchronous: true
                fillMode: Image.PreserveAspectFit
                cache: false
            }

            Text {
                anchors.centerIn: parent
                visible: preview.status === Image.Error || decoder.failed
                text: "Preview unavailable"
                color: Colors.textMuted
                font: Typography.resultSecondary
            }

            Process {
                id: decoder
                property bool failed: false
                running: true
                command: ["bash", "-o", "pipefail", "-c",
                    'cliphist decode "$1" | base64 -w0', "clipboard-preview", root.entry.id]
                stdout: StdioCollector { id: imageOutput }
                onExited: (code, status) => {
                    failed = code !== 0 || status !== 0 || !imageOutput.text;
                    if (!failed)
                        preview.source = "data:image/" + root.entry.image + ";base64," + imageOutput.text;
                }
            }
        }
    }

    TapHandler { onTapped: root.activated() }
}
