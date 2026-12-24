import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Desktop items orbiting the dragon crest. Opened by clicking the crest.
// Rings, inside out: images, folders, documents, apps.
DesktopWidget {
    id: win
    WlrLayershell.namespace: "skyrim-orbit"
    anchors { top: true; bottom: true; left: true; right: true }
    property bool open: false
    property real grow: open ? 1 : 0          // 0 closed .. 1 fully open
    Behavior on grow { NumberAnimation { duration: 650; easing.type: Easing.OutCubic } }
    visible: !remap && (grow > 0.001 || open)
    mask: open ? fullRegion : emptyRegion
    Region { id: fullRegion; item: catcher }
    Region { id: emptyRegion }

    readonly property var rings: [
        { key: "images",  label: "Pictures",    radius: 170, period: 90000,  dir: 1 },
        { key: "folders", label: "Folders",   radius: 265, period: 120000, dir: -1 },
        { key: "docs",    label: "Documents",    radius: 360, period: 150000, dir: 1 },
        { key: "apps",    label: "Apps", radius: 455, period: 190000, dir: -1 }
    ]
    property var items: []
    function ringItems(key) { return items.filter(i => i.ring === key || (key === "docs" && i.ring === "other")) }

    Process {
        id: list
        command: ["python3", "-I", Quickshell.env("HOME") + "/.local/share/skyrim-rice/bridge/desktop-items.py"]
        stdout: StdioCollector { onStreamFinished: { try { win.items = JSON.parse(text) } catch (e) {} } }
    }
    onOpenChanged: if (open) list.running = true

    readonly property real cx: width / 2
    readonly property real cy: height / 2

    // click on empty space closes
    MouseArea { id: catcher; anchors.fill: parent; enabled: win.open; onClicked: win.open = false }

    // dim the wallpaper a little so the rings read well
    Rectangle { anchors.fill: parent; color: "#000000"; opacity: 0.35 * win.grow }

    // faint ring guides
    Repeater {
        model: win.rings
        Rectangle {
            required property var modelData
            required property int index
            readonly property real r: modelData.radius * Math.min(1, Math.max(0, win.grow * 1.4 - index * 0.12))
            x: win.cx - r; y: win.cy - r; width: r * 2; height: r * 2; radius: r
            color: "transparent"
            border.color: Theme.line; border.width: 1
            opacity: 0.22 * win.grow
            visible: win.ringItems(modelData.key).length > 0
        }
    }

    // center crest
    Image {
        source: Theme.asset("emblem.png")
        sourceSize: Qt.size(78, 130)
        x: win.cx - 39; y: win.cy - 65
        opacity: win.grow
        scale: 0.6 + 0.4 * win.grow
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.open = false }
    }

    Repeater {
        model: win.rings
        Item {
            id: ring
            required property var modelData
            required property int index
            readonly property var members: win.ringItems(modelData.key)
            // stagger: inner rings open first
            readonly property real g: Math.min(1, Math.max(0, win.grow * 1.4 - index * 0.12))
            readonly property real r: modelData.radius * g
            property real angle: 0
            property bool held: false
            NumberAnimation on angle {
                from: 0; to: 360 * ring.modelData.dir
                duration: ring.modelData.period
                loops: Animation.Infinite
                running: win.visible
                paused: ring.held
            }
            Repeater {
                model: ring.members
                Item {
                    id: it
                    required property var modelData
                    required property int index
                    readonly property real a: (ring.angle + index * 360 / ring.members.length - 90) * Math.PI / 180
                    width: 64; height: 64
                    x: win.cx + ring.r * Math.cos(a) - width / 2
                    y: win.cy + ring.r * Math.sin(a) - height / 2
                    opacity: ring.g
                    scale: (im.containsMouse ? 1.25 : 1) * (0.5 + 0.5 * ring.g)
                    Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutBack } }
                    z: im.containsMouse ? 10 : 0

                    readonly property string iconSrc: {
                        const d = it.modelData;
                        if (d.ring === "images") return "file://" + d.path;
                        if (d.ring === "folders") return Theme.asset("icon-projects.svg");
                        if (d.ring === "docs") return Theme.asset("icon-documents.svg");
                        if (d.ring === "apps" && d.icon) return d.icon.startsWith("/") ? "file://" + d.icon : Quickshell.iconPath(d.icon, "application-x-executable");
                        return Theme.asset("icon-documents.svg");
                    }
                    // images get a round silver-rimmed thumbnail
                    Rectangle {
                        anchors.centerIn: parent
                        width: 58; height: 58; radius: 29
                        visible: it.modelData.ring === "images"
                        color: "transparent"; border.color: Theme.silver; border.width: 1
                    }
                    Image {
                        id: pic
                        anchors.centerIn: parent
                        width: it.modelData.ring === "images" ? 54 : 44
                        height: width
                        source: it.iconSrc
                        sourceSize: Qt.size(it.modelData.ring === "images" ? 128 : 48, it.modelData.ring === "images" ? 128 : 48)
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        layer.enabled: true
                        layer.effect: MultiEffect {
                            maskEnabled: it.modelData.ring === "images"
                            maskSource: roundMask
                            saturation: it.modelData.ring === "apps" ? -0.85 : 0
                        }
                    }
                    SkyText {
                        anchors.top: parent.bottom
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 150
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideMiddle
                        text: it.modelData.name
                        font.pixelSize: 14
                        opacity: im.containsMouse ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 150 } }
                    }
                    MouseArea {
                        id: im
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onContainsMouseChanged: ring.held = containsMouse
                        onClicked: {
                            const d = it.modelData;
                            Quickshell.execDetached(d.ring === "apps" ? ["gio", "launch", d.path] : ["xdg-open", d.path]);
                            win.open = false;
                        }
                    }
                }
            }
            // ring name, shown while the ring opens
            SkyTitle {
                visible: ring.members.length > 0
                label: ring.modelData.label
                font.pixelSize: 13
                color: Theme.textDim
                x: win.cx - implicitWidth / 2
                y: win.cy - ring.r - 34
                opacity: ring.g * 0.8
            }
        }
    }
    Item {
        id: roundMask
        width: 54; height: 54
        layer.enabled: true
        visible: false
        Rectangle { anchors.fill: parent; radius: 27; color: "black" }
    }
}
