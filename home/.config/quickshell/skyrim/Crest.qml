import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland

// The dragon crest at the top center. Click it to open the orbit of desktop items.
DesktopWidget {
    WlrLayershell.namespace: "skyrim-crest"
    required property var orbit
    anchors.top: true
    margins.top: 4
    implicitWidth: 60; implicitHeight: 64
    Image {
        id: crest
        anchors.horizontalCenter: parent.horizontalCenter
        source: Theme.asset("emblem.png")
        sourceSize: Qt.size(34, 56)
        scale: cm.pressed ? 0.9 : (cm.containsMouse ? 1.15 : 1)
        rotation: orbit.open ? 360 : 0
        Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutBack } }
        Behavior on rotation { NumberAnimation { duration: 700; easing.type: Easing.InOutCubic } }
        layer.enabled: cm.containsMouse
        layer.effect: MultiEffect { shadowEnabled: true; shadowColor: "#BFD8E6"; shadowBlur: 0.8; shadowOpacity: 0.9; shadowVerticalOffset: 0 }
    }
    MouseArea { id: cm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: orbit.open = !orbit.open }
}
