import QtQuick

// Small diamond marker: filled when `on`
Rectangle {
    property bool on: false
    property int size: 7
    width: size; height: size; rotation: 45
    color: on ? Theme.accent : "transparent"
    border.color: on ? Theme.accent : Theme.silver; border.width: 1
    Behavior on color { ColorAnimation { duration: 150 } }
}
