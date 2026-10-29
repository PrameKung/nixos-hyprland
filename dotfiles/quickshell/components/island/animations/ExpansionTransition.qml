import QtQuick
import "../../settings" as AppSettings

SpringAnimation {
    spring: AppSettings.Settings.dynamicIsland.animation.spring * 1.25
    damping: Math.max(
        0.55,
        AppSettings.Settings.dynamicIsland.animation.damping
    )
    mass: AppSettings.Settings.dynamicIsland.animation.mass * 0.875
    epsilon: AppSettings.Settings.dynamicIsland.animation.epsilon
}
