import QtQuick
import QtQuick.Effects
import Quickshell

// Silver app icon: hand-drawn SVG when we have one, else a desaturated theme icon
Item {
    id: root
    property string app: ""
    property string desktopFile: ""
    property int size: 36
    implicitWidth: size; implicitHeight: size

    readonly property var custom: ({
        "firefox": "dock-firefox.svg", "discord": "dock-discord.svg", "dolphin": "dock-dolphin.svg",
        "konsole": "dock-konsole.svg", "steam": "dock-steam.svg", "systemsettings": "dock-settings.svg",
        "spotify": "dock-spotify.svg", "vlc": "dock-vlc.svg", "code": "dock-vscode.svg",
        "vscode": "dock-vscode.svg", "blender": "dock-blender.svg", "jetbrains": "dock-ide.svg"
    })
    readonly property string customFile: {
        const key = (desktopFile + " " + app).toLowerCase();
        for (const k in custom) if (key.includes(k)) return custom[k];
        return "";
    }
    readonly property string themeIcon: {
        const e = DesktopEntries.heuristicLookup(desktopFile || app);
        return Quickshell.iconPath(e?.icon || app.toLowerCase(), "application-x-executable");
    }

    Image {
        anchors.fill: parent
        visible: root.customFile !== ""
        source: root.customFile ? Theme.asset(root.customFile) : ""
        sourceSize: Qt.size(root.size, root.size)
    }
    Image {
        anchors.fill: parent
        visible: root.customFile === ""
        source: root.customFile === "" ? root.themeIcon : ""
        sourceSize: Qt.size(root.size, root.size)
        layer.enabled: visible
        layer.effect: MultiEffect { saturation: -1.0; brightness: 0.08; contrast: 0.1 }
    }
}
