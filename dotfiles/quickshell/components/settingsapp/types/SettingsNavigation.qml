import QtQuick

QtObject {
    property string currentTabId: "dynamic-island"
    readonly property var tabs: [
        { id: "dynamic-island", title: "Dynamic Island", iconName: "dot.svg" },
        { id: "appearance", title: "Appearance", iconName: "sun.svg" },
        { id: "shortcuts", title: "Shortcuts", iconName: "zap.svg" }
    ]
    readonly property var currentTab: tabs.find(tab => tab.id === currentTabId)
        ?? tabs[0]
}
