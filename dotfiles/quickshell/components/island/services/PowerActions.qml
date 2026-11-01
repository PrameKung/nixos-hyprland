pragma Singleton
import QtQuick
import Quickshell

QtObject {
    signal lockRequested()
    function activate(action: string): bool {
        switch (action) {
        case "lock": lockRequested(); return true;
        // hypridle's before_sleep_cmd secures the existing session lock.
        case "suspend": Quickshell.execDetached(["systemctl", "suspend"]); return true;
        case "logout": Quickshell.execDetached(["hyprctl", "dispatch", "exit"]); return true;
        case "reboot": Quickshell.execDetached(["systemctl", "reboot"]); return true;
        case "poweroff": Quickshell.execDetached(["systemctl", "poweroff"]); return true;
        default: return false;
        }
    }
}
