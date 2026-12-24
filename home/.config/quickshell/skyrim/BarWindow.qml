import QtQuick
import Quickshell
import Quickshell.Wayland

// A bottom bar. It slides away when a window overlaps it, and comes back
// while the pointer rests on the screen edge below it.
PanelWindow {
    id: win
    default property alias content: body.data
    property int barHeight: 52
    property int bottomGap: 8
    property bool hasContent: true
    property bool pinned: false        // keep visible (menu or popup is open)
    property int barWidth: 200
    property int sideGap: 10           // gap to the screen side, inside the window so the corner still reveals
    readonly property int side: anchors.left ? -1 : (anchors.right ? 1 : 0)
    implicitWidth: barWidth + (side !== 0 ? sideGap : 0)

    // where the bar sits on screen, for the overlap test
    readonly property real screenX: side < 0 ? sideGap
        : side > 0 ? (screen?.width ?? 1920) - implicitWidth
        : ((screen?.width ?? 1920) - implicitWidth) / 2
    readonly property bool blocked: Bridge.overlaps(screenX, (screen?.height ?? 1080) - implicitHeight, barWidth, implicitHeight)
    property bool revealed: false
    readonly property bool shown: hasContent && (!blocked || revealed || pinned)
    onBlockedChanged: if (!blocked) revealed = false

    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    anchors.bottom: true
    implicitHeight: barHeight + bottomGap
    mask: shown ? fullRegion : edgeRegion
    Region { id: fullRegion; item: body }
    Region { id: edgeRegion; item: edge }

    Item {
        id: body
        x: win.side < 0 ? win.sideGap : 0
        width: win.barWidth
        height: win.barHeight
        y: win.shown ? 0 : win.implicitHeight + 4
        opacity: win.shown ? 1 : 0
        Behavior on y { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 180 } }
        HoverHandler { id: bodyHover }
    }
    // 2px strip on the screen edge: pointer here brings the bar up
    Item {
        id: edge
        width: parent.width; height: 2
        anchors.bottom: parent.bottom
        HoverHandler { id: edgeHover }
    }
    Timer { interval: 120; running: win.blocked && edgeHover.hovered && !win.revealed; onTriggered: win.revealed = true }
    Timer { interval: 450; running: win.revealed && !bodyHover.hovered && !edgeHover.hovered; onTriggered: win.revealed = false }
}
