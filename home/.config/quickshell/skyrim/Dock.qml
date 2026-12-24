import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

// Bottom-center: open apps on the current desktop, grouped by app
BarWindow {
    id: bar
    WlrLayershell.namespace: "skyrim-dock"
    barHeight: 60
    barWidth: Math.max(160, row.implicitWidth + 90)
    hasContent: groups.length > 0

    // [{app, desktopFile, wins: [...]}] in first-seen order
    readonly property var groups: {
        const out = [], idx = {};
        for (const w of Bridge.visibleWindows) {
            const k = w.desktopFile || w.app;
            if (!(k in idx)) { idx[k] = out.length; out.push({ app: w.app, desktopFile: w.desktopFile, wins: [] }); }
            out[idx[k]].wins.push(w);
        }
        return out;
    }

    function clicked(g) {
        if (g.wins.length === 1) return Bridge.toggle(g.wins[0].id);
        const a = g.wins.findIndex(w => w.active);
        Bridge.activate(g.wins[(a + 1) % g.wins.length].id);
    }

    BarFrame { anchors.fill: parent; fillOpacity: 0.62 }
    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 16
        Repeater {
            model: bar.groups
            Item {
                id: cell
                required property var modelData
                readonly property bool active: modelData.wins.some(w => w.active && !w.minimized)
                implicitWidth: 40; implicitHeight: 52
                AppIcon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 4 - (ma.containsMouse ? 3 : 0)
                    size: 36
                    app: cell.modelData.app
                    desktopFile: cell.modelData.desktopFile
                    opacity: cell.active || ma.containsMouse ? 1 : 0.72
                    scale: ma.pressed ? 0.86 : (ma.containsMouse ? 1.15 : 1)
                    Behavior on y { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                    Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutBack } }
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 2
                    spacing: 4
                    Repeater {
                        model: Math.min(3, cell.modelData.wins.length)
                        Rectangle {
                            width: 5; height: 5; rotation: 45
                            color: cell.active ? Theme.accent : Theme.line
                        }
                    }
                }
                MouseArea {
                    id: ma
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                    onClicked: ev => ev.button === Qt.MiddleButton
                        ? Bridge.close(cell.modelData.wins[0].id) : bar.clicked(cell.modelData)
                }
            }
        }
    }
}
