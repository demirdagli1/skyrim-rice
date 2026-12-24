// Skyrim rice window switcher: one row of thumbnails in a silver double frame.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.kwin as KWin
import org.kde.kirigami as Kirigami

KWin.TabBoxSwitcher {
    id: tabBox

    readonly property color fill: "#EE0B1018"
    readonly property color line: "#8A9BB0"
    readonly property color silver: "#B9C7D6"
    readonly property color text: "#E5E0D5"

    component Diamond: Rectangle {
        width: 7; height: 7; rotation: 45
        color: tabBox.silver
    }

    Instantiator {
        active: tabBox.visible
        delegate: PlasmaCore.Dialog {
            location: PlasmaCore.Types.Floating
            visible: true
            backgroundHints: PlasmaCore.Dialog.NoBackground
            flags: Qt.ToolTip | Qt.X11BypassWindowManagerHint
            x: tabBox.screenGeometry.x + tabBox.screenGeometry.width * 0.5 - box.width * 0.5
            y: tabBox.screenGeometry.y + tabBox.screenGeometry.height * 0.5 - box.height * 0.5

            mainItem: FocusScope {
                id: box
                focus: true
                readonly property int cardW: 250
                readonly property int thumbH: Math.round(cardW * tabBox.screenGeometry.height / tabBox.screenGeometry.width)
                readonly property int cardH: thumbH + 58
                width: Math.min(tabBox.screenGeometry.width * 0.9, Math.max(360, list.count * (cardW + list.spacing) - list.spacing + 56))
                height: cardH + 92

                // frame: dark fill, outer + inner hairlines, diamond corners
                Rectangle { anchors.fill: parent; color: tabBox.fill; border.color: tabBox.line; border.width: 1 }
                Rectangle { anchors.fill: parent; anchors.margins: 5; color: "transparent"; border.color: "#4A5666"; border.width: 1 }
                Diamond { x: -3; y: -3 }
                Diamond { x: parent.width - 4; y: -3 }
                Diamond { x: -3; y: parent.height - 4 }
                Diamond { x: parent.width - 4; y: parent.height - 4 }

                Text {
                    id: head
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 16
                    text: list.currentItem ? list.currentItem.caption : ""
                    width: parent.width - 60
                    elide: Text.ElideMiddle
                    horizontalAlignment: Text.AlignHCenter
                    font.family: "Cormorant Garamond"; font.pixelSize: 19; font.weight: Font.DemiBold
                    color: tabBox.text
                }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 46
                    spacing: 10
                    Rectangle { width: 120; height: 1; anchors.verticalCenter: parent.verticalCenter
                        gradient: Gradient { orientation: Gradient.Horizontal
                            GradientStop { position: 0; color: "transparent" } GradientStop { position: 1; color: tabBox.line } } }
                    Diamond { anchors.verticalCenter: parent.verticalCenter }
                    Rectangle { width: 120; height: 1; anchors.verticalCenter: parent.verticalCenter
                        gradient: Gradient { orientation: Gradient.Horizontal
                            GradientStop { position: 0; color: tabBox.line } GradientStop { position: 1; color: "transparent" } } }
                }

                ListView {
                    id: list
                    x: 28; y: 64
                    width: parent.width - 56
                    height: box.cardH
                    orientation: ListView.Horizontal
                    spacing: 16
                    clip: true
                    focus: true
                    model: tabBox.model
                    currentIndex: tabBox.currentIndex
                    highlightMoveDuration: 120
                    highlightFollowsCurrentItem: true
                    keyNavigationWraps: true

                    delegate: MouseArea {
                        id: card
                        required property int index
                        required property var model
                        readonly property string caption: model.caption
                        readonly property bool current: ListView.isCurrentItem
                        width: box.cardW
                        height: box.cardH
                        hoverEnabled: true
                        onClicked: tabBox.model.activate(index)

                        Rectangle {
                            anchors.fill: parent
                            color: card.current ? "#1C2633" : (card.containsMouse ? "#141C27" : "transparent")
                            border.color: card.current ? tabBox.silver : "transparent"
                            border.width: 1
                        }
                        Item {
                            id: thumbBox
                            x: 8; y: 8
                            width: parent.width - 16
                            height: box.thumbH
                            KWin.WindowThumbnail {
                                anchors.fill: parent
                                wId: card.model.windowId
                                opacity: card.current ? 1 : 0.72
                            }
                        }
                        Row {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.top: thumbBox.bottom
                            anchors.topMargin: 10
                            spacing: 8
                            Kirigami.Icon {
                                width: 26; height: 26
                                anchors.verticalCenter: parent.verticalCenter
                                source: card.model.icon
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                width: Math.min(implicitWidth, box.cardW - 60)
                                elide: Text.ElideRight
                                text: card.model.caption
                                font.family: "Cormorant Garamond"; font.pixelSize: 15; font.weight: Font.DemiBold
                                color: card.current ? tabBox.text : "#A9B4C0"
                            }
                        }
                        Diamond { visible: card.current; x: -3; y: -3 }
                        Diamond { visible: card.current; x: card.width - 4; y: card.height - 4 }
                    }
                    onCurrentIndexChanged: tabBox.currentIndex = currentIndex
                }

                Text {
                    anchors.centerIn: list
                    visible: list.count === 0
                    text: "No open windows"
                    font.family: "Cormorant Garamond"; font.pixelSize: 18
                    color: "#A9B4C0"
                }

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Left) list.decrementCurrentIndex()
                    else if (event.key === Qt.Key_Right) list.incrementCurrentIndex()
                    else return
                    tabBox.currentIndex = list.currentIndex
                }
            }

            onSceneGraphError: () => {}
        }
    }
}
