import QtQuick
import "../../settings" as AppSettings

SpringAnimation {
    spring: AppSettings.Settings.dynamicIsland.animation.spring
    damping: AppSettings.Settings.dynamicIsland.animation.damping
    mass: AppSettings.Settings.dynamicIsland.animation.mass
    epsilon: AppSettings.Settings.dynamicIsland.animation.epsilon
}
