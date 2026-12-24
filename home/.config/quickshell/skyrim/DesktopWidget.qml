import QtQuick
import Quickshell
import Quickshell.Wayland

// A transparent window that sits on the desktop, below all app windows
PanelWindow {
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: Theme.preview ? WlrLayer.Overlay : WlrLayer.Bottom
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    // The live wallpaper video shares this layer, and the surface mapped last is on top.
    // Each time the video appears, hide and show again so the widgets come back above it.
    property bool remap: false
    visible: !remap
    Connections {
        target: Toggles
        function onLiveShownChanged() { remap = true; remapTimer.restart() }
    }
    Timer { id: remapTimer; interval: 150; onTriggered: remap = false }
}
