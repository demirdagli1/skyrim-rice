import QtQuick
import Quickshell
import Quickshell.Wayland

// Only used with SKYRIM_PREVIEW=1: shows the wallpaper so screenshots work over open windows
DesktopWidget {
    WlrLayershell.namespace: "skyrim-preview"
    anchors { top: true; bottom: true; left: true; right: true }
    mask: Region {}
    Image { anchors.fill: parent; source: "file://" + Quickshell.env("HOME") + "/.local/share/skyrim-rice/wallpaper-1080.png" }
}
