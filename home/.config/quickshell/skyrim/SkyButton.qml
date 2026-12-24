import QtQuick

// Small text button in the silver frame style
Item {
    id: b
    property string text
    property int pixelSize: 16
    signal clicked()
    implicitWidth: t.implicitWidth + 24
    implicitHeight: 30
    Rectangle {
        anchors.fill: parent
        color: m.containsMouse ? Qt.rgba(0.9, 0.88, 0.84, 0.12) : Qt.rgba(0.04, 0.06, 0.09, 0.6)
        border.color: m.containsMouse ? Theme.silver : Theme.line
        border.width: 1
        Behavior on color { ColorAnimation { duration: 120 } }
    }
    SkyText { id: t; anchors.centerIn: parent; text: b.text; font.pixelSize: b.pixelSize }
    scale: m.pressed ? 0.94 : 1
    Behavior on scale { NumberAnimation { duration: 90 } }
    MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: b.clicked() }
}
