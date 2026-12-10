pragma Singleton

import QtQuick

QtObject {
    readonly property string family: "Noto Sans Thai"

    readonly property font primaryLabel: Qt.font({
        family: family,
        pixelSize: 14,
        weight: Font.Bold
    })
    readonly property font body: Qt.font({
        family: family,
        pixelSize: 14,
        weight: Font.Normal
    })
    readonly property font resultPrimary: Qt.font({
        family: family,
        pixelSize: 14,
        weight: Font.DemiBold
    })
    readonly property font secondary: Qt.font({
        family: family,
        pixelSize: 12,
        weight: Font.Normal
    })
    readonly property font actionLabel: Qt.font({
        family: family,
        pixelSize: 12,
        weight: Font.DemiBold
    })

    readonly property font compactLabel: primaryLabel
    readonly property font soundPercentage: Qt.font({
        family: "Inter",
        pixelSize: 12,
        weight: Font.Bold
    })
    readonly property string notificationFamily: "Inter"
    readonly property font notificationTitle: Qt.font({
        family: notificationFamily,
        pixelSize: 14,
        weight: Font.Bold
    })
    readonly property font notificationBody: Qt.font({
        family: notificationFamily,
        pixelSize: 14,
        weight: Font.Normal
    })
    readonly property font searchInput: body
    readonly property font resultSecondary: secondary
    readonly property font powerLabel: actionLabel
    readonly property font buttonLabel: Qt.font({
        family: notificationFamily,
        pixelSize: 12,
        weight: Font.DemiBold
    })
    readonly property font wallpaperFooter: secondary
}
