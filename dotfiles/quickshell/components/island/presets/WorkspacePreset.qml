import "../templates" as Templates

Templates.StandardTemplate {
    property var targetScreen: null
    property var eventData: ({})

    readonly property var payload: eventData?.payload ?? ({})
    readonly property string workspaceName: {
        if (typeof payload.workspaceName === "string"
                && payload.workspaceName.length > 0)
            return payload.workspaceName;

        if (payload.workspaceId !== undefined && payload.workspaceId !== null)
            return String(payload.workspaceId);

        return "—";
    }

    templateWidth: 160
    compactIconSource: ""
    primaryText: `Workspace ${workspaceName}`
}
