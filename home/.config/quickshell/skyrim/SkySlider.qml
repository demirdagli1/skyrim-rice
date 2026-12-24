import QtQuick

// Thin silver slider with a diamond handle. value is 0..1
Item {
    id: s
    property real value: 0
    signal moved(real v)
    implicitHeight: 22
    function set(v) { v = Math.max(0, Math.min(1, v)); moved(v) }
    Rectangle { id: track; anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 3; color: Theme.line; opacity: 0.35 }
    Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width * s.value; height: 3; color: Theme.accent }
    Rectangle {
        width: 12; height: 12; rotation: 45
        anchors.verticalCenter: parent.verticalCenter
        x: s.width * s.value - width / 2
        color: m.pressed ? "#FFFFFF" : Theme.accent
        border.color: "#0B1018"; border.width: 1
        scale: m.containsMouse ? 1.2 : 1
        Behavior on scale { NumberAnimation { duration: 100 } }
    }
    MouseArea {
        id: m
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPressed: ev => s.set(ev.x / s.width)
        onPositionChanged: ev => { if (pressed) s.set(ev.x / s.width) }
    }
    WheelHandler { onWheel: ev => s.set(s.value + (ev.angleDelta.y > 0 ? 0.05 : -0.05)) }
}
