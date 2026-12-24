pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Night light and "stay awake" switches. Each one holds a stay-awake.py process
// while active; quitting the shell drops both inhibitions.
Singleton {
    id: root
    // night light is on when KWin runs it and we are not inhibiting it
    property bool nightAvailable: true
    property bool nightOn: false
    property bool awake: awakeProc.running
    // do not disturb: only critical notifications are shown
    property bool dnd: false
    // bumped each time the live wallpaper video appears; desktop widgets re-map above it
    property int liveShown: 0
    // live wallpaper: "" (off) or "whiterun"; remembered in a file
    property string live: liveFile.loaded ? liveFile.text().trim() : ""
    readonly property var liveNames: ["", "whiterun"]
    function cycleLive() {
        const next = liveNames[(liveNames.indexOf(live) + 1) % liveNames.length]
        live = next
        liveFile.setText(next + "\n")
        Osd.steps("Live wallpaper", ["Off", "On"], liveNames.indexOf(next))
    }
    FileView {
        id: liveFile
        path: Quickshell.env("HOME") + "/.config/skyrim-rice/live-wallpaper.txt"
        printErrors: false
    }

    function toggleNight() {
        if (nightProc.running) nightProc.running = false
        else if (nightOn) nightProc.running = true
        else Quickshell.execDetached(["qdbus-qt6", "org.kde.kglobalaccel", "/component/kwin",
                "org.kde.kglobalaccel.Component.invokeShortcut", "Toggle Night Color"])
        nightPoll.restart()
    }
    // short sound effects from ~/.local/share/skyrim-rice/sounds; silent in do-not-disturb
    function sound(name) {
        if (dnd) return
        Quickshell.execDetached(["pw-play", "--volume", "0.6", Quickshell.env("HOME") + "/.local/share/skyrim-rice/sounds/" + name + ".wav"])
    }
    function toggleDnd() { dnd = !dnd; Osd.steps("Do not disturb", ["Off", "On"], dnd ? 1 : 0) }
    function toggleAwake() { awakeProc.running = !awakeProc.running }

    Process {
        id: nightProc
        command: ["python3", Quickshell.env("HOME") + "/.local/share/skyrim-rice/bridge/stay-awake.py", "night"]
        onRunningChanged: nightPoll.restart()
    }
    Process {
        id: awakeProc
        command: ["python3", Quickshell.env("HOME") + "/.local/share/skyrim-rice/bridge/stay-awake.py", "awake"]
    }
    Process {
        id: nightRead
        command: ["sh", "-c", "P='org.kde.KWin /org/kde/KWin/NightLight org.freedesktop.DBus.Properties.Get org.kde.KWin.NightLight'; qdbus-qt6 $P available; qdbus-qt6 $P running"]
        stdout: StdioCollector { onStreamFinished: { const v = text.trim().split("\n"); root.nightAvailable = v[0] === "true"; root.nightOn = v[1] === "true" } }
    }
    // KWin fades the colour over a moment; read again shortly after a change
    Timer { id: nightPoll; interval: 600; onTriggered: nightRead.running = true }
    Timer { interval: 5000; running: true; repeat: true; triggeredOnStart: true; onTriggered: nightRead.running = true }
}
