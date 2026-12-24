import QtQuick
import QtMultimedia
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.UPower

// Looping silent video behind the desktop widgets. Pauses when the battery is
// low and while a fullscreen or maximized window hides it.
PanelWindow {
    id: win
    color: "black"
    exclusionMode: ExclusionMode.Ignore
    // Bottom, not Background: Plasma's desktop window rises above the Background
    // layer when clicked and would hide the video behind the still wallpaper
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "skyrim-live-wallpaper"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    anchors { top: true; bottom: true; left: true; right: true }
    mask: Region {}
    visible: Toggles.live !== ""

    // only a fullscreen or maximized window hides the video; normal windows let it play
    readonly property bool covered: Bridge.shownWindows.some(w => w.fullScreen || (w.w >= win.width * 0.99 && w.h >= win.height * 0.92))
    // on battery it keeps playing until the charge drops under 30%
    readonly property bool lowBattery: UPower.onBattery && (UPower.displayDevice?.percentage ?? 1) < 0.3
    readonly property bool playing: visible && !covered && !lowBattery

    // still wallpaper under the video: shows while the video loads, or if it fails
    Image {
        anchors.fill: parent
        source: "file://" + Quickshell.env("HOME") + "/.local/share/skyrim-rice/wallpaper-1080.png"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
    // the player is built fresh each time the video is turned on: one kept across
    // a hide and show of the window stays black
    Loader {
        id: video
        anchors.fill: parent
        active: win.visible && Toggles.live !== ""
        sourceComponent: Item {
            readonly property bool wantPlay: win.playing
            onWantPlayChanged: wantPlay ? player.play() : player.pause()
            MediaPlayer {
                id: player
                source: "file://" + Quickshell.env("HOME") + "/.local/share/skyrim-rice/live/" + Toggles.live + ".webm"
                videoOutput: out
                // loop by hand: the built-in infinite loop sometimes stalls at the end
                onMediaStatusChanged: if (mediaStatus === MediaPlayer.EndOfMedia && win.playing) { position = 0; play() }
                onErrorOccurred: (e, msg) => console.warn("live wallpaper:", msg)
                Component.onCompleted: if (win.playing) play()
            }
            VideoOutput {
                id: out
                anchors.fill: parent
                fillMode: VideoOutput.PreserveAspectCrop
            }
            // watchdog: keeps the player in step with "playing" (after sleep,
            // power changes or a stalled loop the player can be left stopped or frozen)
            Timer {
                interval: 2000; repeat: true; running: true
                property real last: -1
                onTriggered: {
                    const st = player.playbackState
                    if (!win.playing) {
                        if (st === MediaPlayer.PlayingState) player.pause()
                    } else if (st !== MediaPlayer.PlayingState) {
                        console.warn("live wallpaper: should play but state", st, "status", player.mediaStatus, "error", player.errorString)
                        if (player.mediaStatus === MediaPlayer.EndOfMedia) player.position = 0
                        player.play()
                    } else if (player.position === last) {
                        console.warn("live wallpaper: stalled at", player.position, "status", player.mediaStatus)
                        player.stop(); player.play()
                    }
                    last = player.position
                }
            }
        }
    }
    // keep the desktop widgets readable over the brighter video
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#66000000" }
            GradientStop { position: 0.45; color: "#33000000" }
            GradientStop { position: 1.0; color: "#59000000" }
        }
    }
    // tell the desktop widgets to come back above the video once it is mapped
    Timer { id: shownTimer; interval: 400; onTriggered: Toggles.liveShown++ }
    onVisibleChanged: if (visible) shownTimer.restart()
    Component.onCompleted: if (visible) shownTimer.restart()
}
