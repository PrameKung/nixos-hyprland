pragma ComponentBehavior: Bound

import QtQuick
import "../animations" as IslandAnimations

Text {
    id: root

    // Bind value, not text, so the old label survives until fade-out completes.
    property string value
    property bool animateChanges: true
    property bool initialized: false
    property string displayedValue

    text: displayedValue
    opacity: animateChanges ? 0 : 1

    onValueChanged: {
        if (!initialized)
            return;
        fade.stop();
        if (!animateChanges) {
            displayedValue = value;
            opacity = 1;
            return;
        }
        fade.fadeOut = true;
        fade.start();
    }

    Component.onCompleted: {
        initialized = true;
        displayedValue = value;
        if (animateChanges) {
            fade.fadeOut = false;
            fade.start();
        }
    }

    IslandAnimations.TextFade {
        id: fade
        targetItem: root
        onMidpoint: root.displayedValue = root.value
    }
}
