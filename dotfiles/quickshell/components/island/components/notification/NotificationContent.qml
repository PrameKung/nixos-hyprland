pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import "../../theme"

ColumnLayout {
    id: root

    property string title
    property string body
    property url imageSource
    property bool openAvailable: true
    signal closeRequested()
    signal openRequested()

    spacing: NotificationGeometry.gap

    RowLayout {
        Layout.fillWidth: true
        Layout.preferredHeight: NotificationGeometry.contentHeight
        Layout.minimumHeight: NotificationGeometry.contentHeight
        spacing: NotificationGeometry.gap

        Image {
            id: notificationImage
            Layout.preferredWidth: NotificationGeometry.imageSize
            Layout.preferredHeight: NotificationGeometry.imageSize
            source: root.imageSource
            fillMode: Image.PreserveAspectCrop
            layer.enabled: GraphicsInfo.api !== GraphicsInfo.Software
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: imageMask
            }

            Canvas {
                id: accentSampler
                width: 24
                height: 24
                property color accentColor: "transparent"
                property url sampleSource: notificationImage.source
                property url loadedSource

                function loadSample(): void {
                    accentColor = "transparent";
                    if (!available)
                        return;
                    if (loadedSource.toString())
                        unloadImage(loadedSource);
                    loadedSource = sampleSource;
                    if (loadedSource.toString()) {
                        loadImage(loadedSource, Qt.size(width, height));
                        requestPaint();
                    }
                }

                onSampleSourceChanged: loadSample()
                onAvailableChanged: if (available) loadSample()
                onImageLoaded: requestPaint()
                onPaint: {
                    if (!loadedSource.toString() || !isImageLoaded(loadedSource))
                        return;

                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.drawImage(loadedSource.toString(), 0, 0, width, height);
                    const pixels = ctx.getImageData(0, 0, width, height).data;
                    ctx.clearRect(0, 0, width, height);
                    let red = 0;
                    let green = 0;
                    let blue = 0;
                    let total = 0;
                    for (let i = 0; i < pixels.length; i += 4) {
                        const r = pixels[i];
                        const g = pixels[i + 1];
                        const b = pixels[i + 2];
                        const chroma = Math.max(r, g, b) - Math.min(r, g, b);
                        const weight = (1 + chroma) * pixels[i + 3];
                        red += r * weight;
                        green += g * weight;
                        blue += b * weight;
                        total += weight;
                    }

                    if (!total) {
                        accentColor = "transparent";
                        return;
                    }
                    accentColor = Qt.rgba(red / total / 255, green / total / 255, blue / total / 255, 1);
                }
            }

            Rectangle {
                id: imageMask
                anchors.fill: parent
                radius: NotificationGeometry.imageRadius
                visible: false
                layer.enabled: parent.layer.enabled
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: NotificationGeometry.textGap

            Text {
                Layout.fillWidth: true
                text: root.title
                textFormat: Text.PlainText
                font: Typography.notificationTitle
                color: Colors.textPrimary
                elide: Text.ElideRight
                wrapMode: Text.NoWrap
            }

            Text {
                Layout.fillWidth: true
                Layout.preferredHeight: NotificationGeometry.bodyHeight
                text: root.body
                textFormat: Text.PlainText
                font: Typography.notificationBody
                color: Colors.textPrimary
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.preferredHeight: NotificationGeometry.buttonHeight
        spacing: NotificationGeometry.gap

        NotificationButton {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            text: "Close"
            onClicked: root.closeRequested()
        }

        NotificationButton {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            visible: root.openAvailable
            text: "Open App"
            accent: true
            accentColor: accentSampler.accentColor
            onClicked: root.openRequested()
        }
    }
}
