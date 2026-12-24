import QtQuick

// Small flying wyvern, facing left, wings flapping. Mouth is at (mouthX, mouthY).
Item {
    id: d
    width: 200; height: 90
    readonly property real mouthX: 10
    readonly property real mouthY: 50
    property real flap: 0
    SequentialAnimation on flap {
        loops: Animation.Infinite
        NumberAnimation { from: 0; to: 1; duration: 230; easing.type: Easing.InOutSine }
        NumberAnimation { from: 1; to: 0; duration: 230; easing.type: Easing.InOutSine }
    }
    // far wing, behind the body
    Image {
        source: Theme.asset("dragon-wing.svg")
        sourceSize: Qt.size(110, 80)
        x: 96; y: 47 - 76
        opacity: 0.6
        transform: Rotation { origin.x: 8; origin.y: 74; angle: -30 + 55 * d.flap }
    }
    Image { source: Theme.asset("dragon-body.svg"); sourceSize: Qt.size(200, 90) }
    // near wing
    Image {
        source: Theme.asset("dragon-wing.svg")
        sourceSize: Qt.size(130, 95)
        x: 86; y: 50 - 88
        transform: Rotation { origin.x: 10; origin.y: 88; angle: -40 + 65 * d.flap }
    }
}
