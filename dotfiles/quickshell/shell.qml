pragma ComponentBehavior: Bound

import Quickshell
import "components/island" as IslandComponents
import "components/launcher" as LauncherComponents
import "components/lock" as LockComponents
import "components/polkit" as PolkitComponents

ShellRoot {
    IslandComponents.Island {}
    LauncherComponents.Launcher {}
    LockComponents.LockScreen {}
    PolkitComponents.AuthenticationAgent {}
}
