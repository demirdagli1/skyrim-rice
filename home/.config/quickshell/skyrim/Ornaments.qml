import QtQuick
import Quickshell
import Quickshell.Wayland

// Silver lines drawn straight onto the wallpaper. Clicks pass through.
DesktopWidget {
    id: w
    WlrLayershell.namespace: "skyrim-ornaments"
    anchors { top: true; bottom: true; left: true; right: true }
    mask: Region {}

    // top hairline with the dragon crest in the middle
    Rectangle {
        x: 40; y: 26; width: parent.width / 2 - 80; height: 1
        gradient: Gradient { orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "transparent" }
            GradientStop { position: 1; color: Qt.rgba(0.73, 0.78, 0.84, 0.6) } }
    }
    Rectangle {
        x: parent.width / 2 + 40; y: 26; width: parent.width / 2 - 80; height: 1
        gradient: Gradient { orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Qt.rgba(0.73, 0.78, 0.84, 0.6) }
            GradientStop { position: 1; color: "transparent" } }
    }
    Repeater {
        model: [-1, 1]
        Rectangle {
            required property int modelData
            width: 6; height: 6; rotation: 45
            color: Theme.silver
            x: parent.width / 2 + modelData * 48 - 3; y: 23
        }
    }
    // left rail
    Image {
        source: Theme.asset("left-rail.svg")
        x: 10; y: 46
        sourceSize: Qt.size(26, parent.height - 300)
        fillMode: Image.Stretch
        width: 26; height: parent.height - 300
        opacity: 0.8
    }
}
