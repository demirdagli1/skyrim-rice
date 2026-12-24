pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

// State for the small on-screen indicator above the bottom-right bar.
// Plasma's own popups are off (plasmarc [OSD] Enabled=false), so volume and
// brightness changes from the keyboard keys are shown here too.
Singleton {
    id: root
    property string title: ""
    property var labels: []      // step names, e.g. power modes; empty = show `value` as a bar
    property int index: 0
    property real value: 0
    property int serial: 0       // bumps on every show, restarts the hide timer
    function steps(t, ls, i) { title = t; labels = ls; index = i; serial++ }
    function level(t, v) { title = t; labels = []; value = v; serial++ }

    // values settle at startup; ignore changes until then
    property bool ready: false
    Timer { interval: 2500; running: true; onTriggered: root.ready = true }

    // ---- volume (keys, apps, any source)
    readonly property var sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: [root.sink] }
    Connections {
        target: root.sink?.audio ?? null
        function onVolumeChanged() { if (root.ready) root.level("Volume", root.sink.audio.volume) }
        function onMutedChanged() { if (root.ready) root.steps("Volume", ["On", "Muted"], root.sink.audio.muted ? 1 : 0) }
    }

    // ---- brightness, from PowerDevil's signal
    property int briMax: 1
    Process {
        running: true
        command: ["qdbus-qt6", "org.kde.Solid.PowerManagement", "/org/kde/Solid/PowerManagement/Actions/BrightnessControl", "brightnessMax"]
        stdout: StdioCollector { onStreamFinished: root.briMax = +text.trim() || 1 }
    }
    Process {
        id: briWatch
        running: true
        command: ["gdbus", "monitor", "--session", "--dest", "org.kde.Solid.PowerManagement",
                  "--object-path", "/org/kde/Solid/PowerManagement/Actions/BrightnessControl"]
        stdout: SplitParser {
            onRead: line => {
                const m = line.match(/brightnessChanged \((?:int32 )?(\d+),\)/)
                if (m && root.ready) root.level("Brightness", +m[1] / root.briMax)
            }
        }
        onRunningChanged: if (!running) restartWatch.start()
    }
    Timer { id: restartWatch; interval: 3000; onTriggered: briWatch.running = true }
}
