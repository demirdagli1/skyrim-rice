import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support

// Invisible. Plasma sends Meta / Alt+F1 to a launcher applet; this one
// passes it on to the Quickshell launcher over DBus.
PlasmoidItem {
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: compactRepresentation
    compactRepresentation: Item { implicitWidth: 1; implicitHeight: 1 }
    fullRepresentation: Item { implicitWidth: 1; implicitHeight: 1 }

    P5Support.DataSource {
        id: exec
        engine: "executable"
        onNewData: source => disconnectSource(source)
    }
    Connections {
        target: Plasmoid
        function onActivated() {
            exec.connectSource("qdbus-qt6 org.skyrim.Bridge /Bridge org.skyrim.Bridge.ToggleLauncher")
        }
    }
}
