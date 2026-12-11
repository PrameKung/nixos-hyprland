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
    readonly property font sliderPercentage: Qt.font({
        family: family,
        pixelSize: 12,
        weight: Font.Bold
    })
    readonly property font notificationTitle: primaryLabel
    readonly property font notificationBody: body
    readonly property font searchInput: body
    readonly property font resultSecondary: secondary
    readonly property font powerLabel: actionLabel
    readonly property font buttonLabel: actionLabel
    readonly property font wallpaperSearch: Qt.font({ family: "Inter", pixelSize: 14, weight: Font.Normal })
    readonly property font wallpaperFooter: Qt.font({ family: wallpaperSearch.family, pixelSize: 12, weight: Font.Normal })
}
