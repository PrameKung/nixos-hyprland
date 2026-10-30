pragma ComponentBehavior: Bound

import Quickshell
import "components/launcher" as LauncherComponents
import "components/lock" as LockComponents
import "components/polkit" as PolkitComponents

ShellRoot {
    LauncherComponents.Launcher {}
    LockComponents.LockScreen {}
    PolkitComponents.AuthenticationAgent {}
}
