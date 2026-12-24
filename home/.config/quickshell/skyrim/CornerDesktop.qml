import QtQuick
import Quickshell
import Quickshell.Wayland

// Bottom-right corner: click shows the desktop (click again to bring windows back).
// Hovering it also brings up the right bar, like the rest of the bottom edge.
PanelWindow {
    WlrLayershell.namespace: "skyrim-corner"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    required property var rightBar
    anchors { bottom: true; right: true }
    implicitWidth: 10; implicitHeight: 10
    Rectangle {
        width: 8; height: 8; rotation: 45
        anchors.centerIn: parent
        color: Theme.silver
        opacity: cm.containsMouse ? 0.9 : 0
        Behavior on opacity { NumberAnimation { duration: 150 } }
    }
    MouseArea {
        id: cm
        anchors.fill: parent
        hoverEnabled: true
        onContainsMouseChanged: if (containsMouse && rightBar.blocked) rightBar.revealed = true
        onClicked: Bridge.toggleDesktop()
    }
}
