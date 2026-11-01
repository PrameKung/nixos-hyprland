pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "components/island/services" as IslandServices
import "components/island" as IslandComponents
import "components/lock" as LockComponents
import "components/polkit" as PolkitComponents

ShellRoot {
    IslandComponents.Island {}
    LockComponents.LockScreen { id: lockScreen }
    Connections {
        target: IslandServices.PowerActions
        function onLockRequested() { lockScreen.lock(); }
    }
    PolkitComponents.AuthenticationAgent {}
}
