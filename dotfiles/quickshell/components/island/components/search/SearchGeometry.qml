pragma Singleton
import QtQuick
QtObject {
    readonly property int inputHeight: 32
    readonly property int dividerGap: 6
    readonly property int dividerHeight: 1
    readonly property int resultsGap: 5
    readonly property int rowHeight: 48
    readonly property int rowGap: 6
    readonly property int maxVisibleRows: 5
    readonly property int rowPadding: 6
    readonly property int iconSize: 36
    readonly property int searchIconSize: 20
    readonly property int contentGap: 12
    readonly property int rowRadius: 8
    readonly property int iconRadius: 12

    function contentHeight(resultCount: int): int {
        const rows = Math.max(1, Math.min(resultCount, maxVisibleRows));
        return inputHeight + dividerGap + dividerHeight + resultsGap
            + rows * rowHeight + (rows - 1) * rowGap;
    }
}
