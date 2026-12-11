pragma Singleton
import QtQuick
QtObject {
    readonly property int inputHeight: 32
    readonly property int dividerGap: 6
    readonly property int dividerHeight: 1
    readonly property int resultsGap: 5
    readonly property int rowHeight: 48
    readonly property int imagePreviewHeight: 96
    readonly property int imageRowHeight: rowHeight + imagePreviewHeight + rowPadding
    readonly property int rowGap: 6
    readonly property int maxVisibleRows: 5
    readonly property int rowPadding: 6
    readonly property int iconSize: 36
    readonly property int searchIconSize: 20
    readonly property int contentGap: 12
    readonly property int rowRadius: 8
    readonly property int iconRadius: 12

    function contentHeight(entries: var): int {
        const rows = Math.min(entries.length, maxVisibleRows);
        const maxHeight = maxVisibleRows * rowHeight + (maxVisibleRows - 1) * rowGap;
        let height = 0;
        for (let index = 0; index < rows; ++index)
            height += (index ? rowGap : 0) + (entries[index].image ? imageRowHeight : rowHeight);
        return inputHeight + dividerGap + dividerHeight + resultsGap
            + Math.max(rowHeight, Math.min(maxHeight, height));
    }
}
