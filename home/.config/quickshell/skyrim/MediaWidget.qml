import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Services.Mpris

// Now playing, bottom-left
DesktopWidget {
    id: w
    WlrLayershell.namespace: "skyrim-media"
    anchors { bottom: true; left: true }
    margins { bottom: 100; left: 24 }
    implicitWidth: 310
    implicitHeight: player ? 150 : 100

    readonly property var player: {
        const ps = Mpris.players.values;
        // an idle background player (paused, no track) does not count as music
        return ps.find(p => p.isPlaying) ?? ps.find(p => (p.trackTitle || "") !== "") ?? null;
    }
    function fmt(s) {
        if (!(s > 0)) return "0:00";
        s = Math.floor(s);
        return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0");
    }
    // Mpris position is not pushed by players; poll it
    Timer {
        interval: 500; repeat: true
        running: w.player !== null && w.player.isPlaying
        onTriggered: w.player.positionChanged()
    }

    property var bars: []
    Process {
        running: w.player !== null && w.player.isPlaying
        command: ["cava", "-p", Quickshell.env("HOME") + "/.local/share/skyrim-rice/cava.conf"]
        stdout: SplitParser { onRead: data => w.bars = data.split(";").filter(x => x !== "").map(Number) }
        onRunningChanged: if (!running) w.bars = []
    }

    SkyFrame { anchors.fill: parent; corners: false }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 4
        RowLayout {
            spacing: 10
            Image { source: Theme.asset("music-note.svg"); sourceSize: Qt.size(30, 30) }
            ColumnLayout {
                spacing: -2
                Layout.fillWidth: true
                SkyText { Layout.fillWidth: true; elide: Text.ElideRight; font.pixelSize: 19; font.weight: Font.DemiBold
                          text: !w.player ? "The bard is silent" : (w.player.trackArtist || w.player.identity || "Playing") }
                SkyText { Layout.fillWidth: true; elide: Text.ElideRight; font.pixelSize: 17; color: Theme.textDim
                          text: !w.player ? "Nothing is playing" : (w.player.trackTitle || "Untitled track") }
            }
        }
        // audio bars, rise and fall with the music
        Row {
            Layout.fillWidth: true
            Layout.preferredHeight: 24
            spacing: 2
            Repeater {
                model: 30
                Item {
                    required property int index
                    width: (w.implicitWidth - 24 - 29 * 2) / 30; height: 24
                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: Math.max(1, 24 * (w.bars[index] ?? 0) / 100)
                        color: Theme.silver
                        opacity: 0.35 + 0.5 * (w.bars[index] ?? 0) / 100
                    }
                }
            }
        }
        RowLayout {
            Layout.fillWidth: true
            visible: w.player !== null
            spacing: 8
            Item {
                Layout.fillWidth: true
                height: 3
                Rectangle { anchors.fill: parent; color: Theme.line; opacity: 0.3 }
                Rectangle {
                    height: parent.height
                    width: parent.width * (w.player && w.player.length > 0 ? Math.min(1, w.player.position / w.player.length) : 0)
                    color: Theme.accent
                }
            }
            SkyText {
                font.pixelSize: 16; color: Theme.textDim
                text: w.fmt(w.player?.position) + " / " + w.fmt(w.player?.length)
            }
        }
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            visible: w.player !== null
            spacing: 26
            Repeater {
                model: [
                    { glyph: "⏮", act: () => w.player?.previous() },
                    { glyph: "", act: () => w.player?.togglePlaying() },
                    { glyph: "⏭", act: () => w.player?.next() }
                ]
                SkyText {
                    required property var modelData
                    required property int index
                    text: index === 1 ? (w.player?.isPlaying ? "⏸" : "▶") : modelData.glyph
                    font.family: "Noto Sans Symbols 2"
                    font.pixelSize: index === 1 ? 22 : 16
                    color: bm.containsMouse ? "#FFFFFF" : Theme.text
                    scale: bm.pressed ? 0.85 : (bm.containsMouse ? 1.15 : 1)
                    Behavior on scale { NumberAnimation { duration: 120 } }
                    MouseArea { id: bm; anchors.fill: parent; anchors.margins: -6; hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor; onClicked: modelData.act() }
                }
            }
        }
    }
}
