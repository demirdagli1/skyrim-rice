import QtQuick

// Icon for a quick-access entry: the app's own icon for "app:" targets, else a rice asset
Item {
    id: root
    property var entry: ({})
    property int size: 42
    implicitWidth: size; implicitHeight: size
    readonly property bool isApp: (entry?.target ?? "").startsWith("app:")
    readonly property bool useAppIcon: isApp && !(entry?.icon)

    AppIcon {
        anchors.centerIn: parent
        visible: root.useAppIcon
        size: root.size
        desktopFile: root.isApp ? root.entry.target.slice(4) : ""
    }
    Image {
        anchors.centerIn: parent
        visible: !root.useAppIcon
        source: root.useAppIcon ? "" : Theme.asset(root.entry?.icon || "emblem.png")
        sourceSize: Qt.size(root.size, root.size)
    }
}
