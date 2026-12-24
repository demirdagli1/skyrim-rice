import QtQuick

// Single-line text field in the silver frame style
Item {
    id: f
    property alias text: input.text
    property string placeholder: ""
    function focusInput() { input.forceActiveFocus() }
    implicitHeight: 30
    Rectangle { anchors.fill: parent; color: "#0B0E14"; border.color: input.activeFocus ? Theme.silver : Theme.line; border.width: 1 }
    TextInput {
        id: input
        anchors.fill: parent
        anchors.leftMargin: 8; anchors.rightMargin: 8
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        color: Theme.text
        font.family: Theme.bodyFont
        font.pixelSize: 16
        font.weight: Font.DemiBold
        selectByMouse: true
        selectionColor: "#405060"
        SkyText { anchors.verticalCenter: parent.verticalCenter; visible: !input.text; text: f.placeholder; color: Theme.textDim; font.italic: true }
    }
}
