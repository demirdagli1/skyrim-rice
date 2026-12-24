import QtQuick

// Thin double silver frame with diamond corners, like the SkyUI boxes
Item {
    id: root
    property real fillOpacity: Theme.fillOpacity
    property bool corners: true

    Rectangle {
        anchors.fill: parent
        color: Theme.fill
        opacity: root.fillOpacity
    }
    Rectangle {
        anchors.fill: parent
        color: "transparent"
        border.color: Theme.line
        border.width: 1
        opacity: 0.7
    }
    Rectangle {
        anchors.fill: parent
        anchors.margins: 4
        color: "transparent"
        border.color: Theme.line
        border.width: 1
        opacity: 0.22
    }
    Repeater {
        model: root.corners ? 4 : 0
        Rectangle {
            width: 7; height: 7
            rotation: 45
            color: Theme.fill
            border.color: Theme.silver
            border.width: 1
            x: (index % 2 === 0 ? 0 : root.width) - width / 2
            y: (index < 2 ? 0 : root.height) - height / 2
        }
    }
}
