import QtQuick
import QtCore
import QtMultimedia

// The desktop's live wallpaper video, behind the lock screen. Kept in its own
// file: if video support fails to load, only this part is lost and the still
// wallpaper under it stays.
Item {
    id: root
    readonly property string home: StandardPaths.writableLocation(StandardPaths.HomeLocation).toString().replace("file://", "")
    visible: player.playbackState === MediaPlayer.PlayingState

    MediaPlayer {
        id: player
        source: "file://" + root.home + "/.local/share/skyrim-rice/live/whiterun.webm"
        videoOutput: out
        // loop by hand: the built-in infinite loop sometimes stalls at the end
        onMediaStatusChanged: if (mediaStatus === MediaPlayer.EndOfMedia) { position = 0; play() }
        Component.onCompleted: play()
    }
    VideoOutput {
        id: out
        anchors.fill: parent
        fillMode: VideoOutput.PreserveAspectCrop
    }
    Timer {
        interval: 2000; repeat: true; running: true
        property real last: -1
        onTriggered: {
            if (player.playbackState === MediaPlayer.PlayingState && player.position === last) { player.stop(); player.play() }
            last = player.position
        }
    }
}
