import QtQuick
import Quickshell
import Quickshell.Wayland

// Scrollable quick-access column on the left
DesktopWidget {
    WlrLayershell.namespace: "skyrim-quicknav"
    anchors { top: true; left: true }
    margins { top: 64; left: 40 }
    implicitWidth: 104
    implicitHeight: 700

    required property var navEditor

    Flickable {
        id: list
        anchors.fill: parent
        clip: true
        contentHeight: col.implicitHeight
        boundsBehavior: Flickable.StopAtBounds
      Column {
        id: col
        width: list.width
        spacing: 10
      Repeater {
        model: NavConfig.entries
        delegate: Item {
            id: d
            required property var modelData
            width: list.width; height: 76
            readonly property bool hot: ma.containsMouse

            NavIcon {
                id: ic
                anchors.horizontalCenter: parent.horizontalCenter
                y: 2
                entry: d.modelData
                size: 42
                scale: ma.pressed ? 0.9 : (d.hot ? 1.12 : 1)
                opacity: d.hot ? 1 : 0.82
                Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutBack } }
                Behavior on opacity { NumberAnimation { duration: 140 } }
            }
            SkyText {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: ic.bottom; anchors.topMargin: 4
                text: d.modelData.name
                font.pixelSize: 18
                font.weight: Font.DemiBold
                color: d.hot ? "#FFFFFF" : Theme.text
            }
            MouseArea {
                id: ma
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: ev => ev.button === Qt.RightButton ? navEditor.open = true : NavConfig.open(d.modelData)
            }
        }
      }
        SkyText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "✎ edit"
            font.pixelSize: 13
            color: em.containsMouse ? Theme.text : Theme.textDim
            opacity: em.containsMouse || navHover.hovered ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 200 } }
            MouseArea { id: em; anchors.fill: parent; anchors.margins: -4; hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor; onClicked: navEditor.open = true }
        }
      }
    }
    HoverHandler { id: navHover }
}
