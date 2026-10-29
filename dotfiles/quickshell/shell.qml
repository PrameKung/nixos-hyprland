pragma ComponentBehavior: Bound

import Quickshell
import "components/island" as IslandComponents
import "components/launcher" as LauncherComponents
import "components/lock" as LockComponents
import "components/notifications" as NotificationComponents
import "components/polkit" as PolkitComponents
import "components/power" as PowerComponents
import "components/settings" as AppSettings
import "components/settingsapp" as SettingsAppComponents

ShellRoot {
    IslandComponents.BrightnessSource {
        id: brightness
    }

    NotificationComponents.Notifications {
        id: notifications
    }
    PolkitComponents.AuthenticationAgent {}
    LauncherComponents.Launcher {}
    PowerComponents.PowerMenu {}
    LockComponents.LockScreen {}
    SettingsAppComponents.SettingsApp {}

    Variants {
        model: AppSettings.Settings.dynamicIsland.enabled
            ? Quickshell.screens
            : []

        IslandComponents.Island {
            required property var modelData
            screen: modelData
            notificationSource: notifications
            brightnessSource: brightness
        }
    }
}
