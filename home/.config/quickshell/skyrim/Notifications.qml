import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import QtQuick.Particles
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications

// Notification popups, top right. They fade out after a few seconds,
// stay while the pointer is on them, and have a close button.
PanelWindow {
    id: win
    WlrLayershell.namespace: "skyrim-notifications"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    anchors { top: true; right: true }
    margins { right: 16 }
    // wider and taller than the cards so the dragon has room to fly; only the card column takes clicks
    readonly property int cardWidth: 380
    implicitWidth: 760
    implicitHeight: Math.max(1, Math.min(list.contentHeight + 60, 960))
    mask: Region { item: clickArea }
    Item { id: clickArea; x: win.width - win.cardWidth; y: list.y; width: win.cardWidth; height: list.contentHeight }

    readonly property int timeout: 4000

    NotificationServer {
        id: server
        actionsSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        imageSupported: true
        keepOnReload: false
        onNotification: n => { n.tracked = !Toggles.dnd || n.urgency === NotificationUrgency.Critical; if (n.tracked) Toggles.sound("notify") }
    }

    ListView {
        id: list
        y: 36
        width: parent.width
        height: parent.height - 36
        spacing: 10
        interactive: false
        model: server.trackedNotifications
        add: Transition {
            NumberAnimation { property: "x"; from: 420; to: 0; duration: 260; easing.type: Easing.OutCubic }
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 200 }
        }
        remove: Transition {
            NumberAnimation { property: "x"; to: 420; duration: 300; easing.type: Easing.InCubic }
            NumberAnimation { property: "opacity"; to: 0; duration: 300 }
        }
        displaced: Transition { NumberAnimation { property: "y"; duration: 220; easing.type: Easing.OutCubic } }

        delegate: Item {
            id: card
            required property var modelData
            readonly property var n: modelData
            width: list.width
            height: col.implicitHeight + 28
            readonly property real cx: width - win.cardWidth   // left edge of the visible card

            HoverHandler { id: hover; enabled: !card.burning }
            property bool burning: false
            // critical ones stay until closed
            Timer {
                interval: win.timeout
                running: !hover.hovered && !card.burning && card.n?.urgency !== NotificationUrgency.Critical
                onTriggered: burn.start()
            }

            // ---- the burn: a dragon flies over, breathes fire, the card burns away right to left
            property real fly: 0        // 0..1 dragon flight
            property real ash: 0        // 0..1 how much has burnt
            SequentialAnimation {
                id: burn
                ScriptAction { script: { card.burning = true; Toggles.sound("burn") } }
                ParallelAnimation {
                    NumberAnimation { target: card; property: "fly"; from: 0; to: 1; duration: 1500; easing.type: Easing.InOutSine }
                    SequentialAnimation {
                        PauseAnimation { duration: 420 }
                        NumberAnimation { target: card; property: "ash"; from: 0; to: 1.08; duration: 1000; easing.type: Easing.InQuad }
                    }
                }
                PauseAnimation { duration: 250 }
                ScriptAction { script: card.n?.expire() }
            }

            Item {
                id: face
                x: card.cx; width: win.cardWidth; height: parent.height
                layer.enabled: card.burning
                layer.effect: MultiEffect {
                    maskEnabled: true
                    maskSource: burnMask
                    maskThresholdMin: card.ash
                    maskSpreadAtMin: 0.08
                }
                SkyFrame { anchors.fill: parent; fillOpacity: 0.92 }
                RowLayout {
                    x: 14; y: 14
                    width: parent.width - 28
                    spacing: 12
                    Image {
                        Layout.alignment: Qt.AlignTop
                        Layout.preferredWidth: 40; Layout.preferredHeight: 40
                        visible: source != ""
                        source: card.n?.image || (card.n?.appIcon ? Quickshell.iconPath(card.n?.appIcon, true) : "")
                        sourceSize: Qt.size(80, 80)
                        fillMode: Image.PreserveAspectFit
                    }
                    ColumnLayout {
                        id: col
                        Layout.fillWidth: true
                        spacing: 2
                        RowLayout {
                            Layout.fillWidth: true
                            SkyText { Layout.fillWidth: true; elide: Text.ElideRight; text: card.n?.appName; font.pixelSize: 13; color: Theme.textDim }
                            Item {
                                implicitWidth: 18; implicitHeight: 18
                                SkyText { anchors.centerIn: parent; text: "✕"; font.pixelSize: 14
                                          color: xm.containsMouse ? "#FFFFFF" : Theme.textDim }
                                MouseArea { id: xm; anchors.fill: parent; anchors.margins: -4; hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor; onClicked: card.n?.dismiss() }
                            }
                        }
                        SkyText { Layout.fillWidth: true; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight
                                  text: card.n?.summary; font.pixelSize: 17 }
                        SkyText { Layout.fillWidth: true; visible: text !== ""; wrapMode: Text.Wrap; maximumLineCount: 4; elide: Text.ElideRight
                                  textFormat: Text.StyledText; text: card.n?.body; font.pixelSize: 15; color: Theme.textDim; font.weight: Font.Medium }
                        Flow {
                            Layout.fillWidth: true
                            Layout.topMargin: 4
                            visible: card.n?.actions.length > 0
                            spacing: 6
                            Repeater {
                                model: card.n?.actions
                                SkyButton { required property var modelData; text: modelData.text; pixelSize: 14; onClicked: modelData.invoke() }
                            }
                        }
                    }
                }
                // click on the card runs the default action if the app gave one
                TapHandler {
                    enabled: !card.burning
                    onTapped: {
                        const d = card.n?.actions.find(a => a.identifier === "default");
                        if (d) d.invoke(); else card.n?.dismiss();
                    }
                }
            }
            // glowing ember edge just behind the burn front
            Rectangle {
                x: card.cx; width: win.cardWidth; height: parent.height
                visible: card.burning
                gradient: Gradient {
                    GradientStop { position: 0; color: "#FFD27A" }
                    GradientStop { position: 1; color: "#E0561B" }
                }
                layer.enabled: card.burning
                layer.effect: MultiEffect {
                    maskEnabled: true
                    maskSource: burnMask
                    maskThresholdMin: Math.max(0, card.ash - 0.07)
                    maskThresholdMax: Math.min(1, card.ash + 0.005)
                    maskSpreadAtMin: 0.04
                    maskSpreadAtMax: 0.04
                }
            }
            Image {
                id: burnMask
                source: Theme.asset("burn-mask.png")
                width: win.cardWidth; height: card.height
                visible: false
                layer.enabled: true
            }

            ParticleSystem { id: sparks; running: card.burning }
            // embers rising from the burn front
            ImageParticle { system: sparks; groups: ["ember"]; source: Theme.asset("glow.png")
                            color: "#FFB04A"; colorVariation: 0.15; alpha: 0.9; entryEffect: ImageParticle.Fade }
            Emitter {
                system: sparks; group: "ember"
                enabled: card.ash > 0.02 && card.ash < 1
                x: card.cx + win.cardWidth * (1 - card.ash); y: 0
                width: 24; height: card.height
                emitRate: 140; lifeSpan: 900; lifeSpanVariation: 400
                size: 7; sizeVariation: 4; endSize: 1
                velocity: AngleDirection { angle: 270; angleVariation: 40; magnitude: 60; magnitudeVariation: 40 }
                acceleration: PointDirection { y: -40 }
            }
            // fire breath from the dragon's mouth
            ImageParticle { system: sparks; groups: ["fire"]; source: Theme.asset("glow.png")
                            color: "#FF7A2A"; colorVariation: 0.2; alpha: 0.85; entryEffect: ImageParticle.Scale }
            Emitter {
                system: sparks; group: "fire"
                enabled: card.fly > 0.18 && card.fly < 0.75
                x: dragon.x + dragon.mouthX * dragon.scale; y: dragon.y + dragon.mouthY * dragon.scale
                width: 4; height: 4
                emitRate: 260; lifeSpan: 420; lifeSpanVariation: 120
                size: 18; sizeVariation: 6; endSize: 4
                velocity: AngleDirection { angle: 120; angleVariation: 18; magnitude: 320; magnitudeVariation: 80 }
            }

            Dragon {
                id: dragon
                visible: card.burning && card.fly < 1
                scale: 0.75
                transformOrigin: Item.TopLeft
                // in from the right edge above the card, out past its left side
                x: (card.width + 30) - card.fly * (card.width + 30 - card.cx + 220)
                y: -78 + 26 * Math.sin(card.fly * Math.PI)
            }
        }
    }
}
