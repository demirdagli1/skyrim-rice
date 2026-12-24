pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Window and desktop state from KWin, via skyrim-bridge.py
Singleton {
    id: root
    property var windows: []
    property var desktops: []
    property int current: 0
    readonly property string currentId: desktops[current]?.id ?? ""

    // windows on the current desktop that are not minimized
    readonly property var visibleWindows: windows.filter(w => w.onAll || w.desktops.includes(currentId))
    readonly property var shownWindows: visibleWindows.filter(w => !w.minimized)

    // true when any shown window overlaps the screen rectangle (x, y, w, h)
    function overlaps(x, y, w, h) {
        if (Theme.preview) return false;
        return shownWindows.some(v => v.x < x + w && v.x + v.w > x && v.y < y + h && v.y + v.h > y);
    }

    signal launcherToggled()
    property bool launcherOpen: false

    function send(cmd) { proc.write(cmd + "\n") }
    function toggle(id) { send("toggle " + id) }
    function activate(id) { send("activate " + id) }
    function close(id) { send("close " + id) }
    function switchDesktop(i) { send("desktop " + i) }
    // bottom-right corner: hide every window on this desktop, click again to bring the same ones back
    property var hiddenForDesktop: []
    function toggleDesktop() {
        const shown = shownWindows.map(w => w.id)
        if (shown.length > 0) { hiddenForDesktop = shown; send("minimize " + shown.join(",")) }
        else if (hiddenForDesktop.length > 0) { send("restore " + hiddenForDesktop.join(",")); hiddenForDesktop = [] }
    }

    Process {
        id: proc
        running: true
        stdinEnabled: true
        command: ["python3", "-I", Quickshell.env("HOME") + "/.local/share/skyrim-rice/bridge/skyrim-bridge.py"]
        stdout: SplitParser {
            onRead: data => {
                let m;
                try { m = JSON.parse(data) } catch (e) { return }
                if (m.type === "state") {
                    root.windows = m.windows;
                    root.desktops = m.desktops;
                    root.current = m.current;
                } else if (m.type === "launcher") {
                    root.launcherToggled();
                }
            }
        }
        // restart if it ever dies
        onRunningChanged: if (!running) restart.start()
    }
    Timer { id: restart; interval: 2000; onTriggered: proc.running = true }
}
