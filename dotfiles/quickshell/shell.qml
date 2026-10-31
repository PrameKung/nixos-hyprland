pragma ComponentBehavior: Bound

import Quickshell
import "components/island" as IslandComponents
import "components/lock" as LockComponents
import "components/polkit" as PolkitComponents

ShellRoot {
    IslandComponents.Island {}
    LockComponents.LockScreen {}
    PolkitComponents.AuthenticationAgent {}
}
