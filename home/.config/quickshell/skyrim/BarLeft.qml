import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

// Bottom-left: dragon launcher button and desktop numerals
BarWindow {
    id: bar
    WlrLayershell.namespace: "skyrim-bar-left"
    anchors.left: true
    barWidth: row.implicitWidth + 64
    pinned: Bridge.launcherOpen

    readonly property var numerals: ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]

    BarFrame { anchors.fill: parent }
    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 14

        Image {
            source: Theme.asset("emblem.png")
            sourceSize: Qt.size(24, 40)
            scale: dm.pressed ? 0.88 : (dm.containsMouse ? 1.14 : 1)
            Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutBack } }
            MouseArea { id: dm; anchors.fill: parent; anchors.margins: -6; hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor; onClicked: Bridge.launcherToggled() }
        }
        Rectangle { width: 1; height: 26; color: Theme.line; opacity: 0.5 }
        Repeater {
            model: Bridge.desktops
            Item {
                required property int index
                readonly property bool cur: index === Bridge.current
                implicitWidth: Math.max(22, t.implicitWidth); implicitHeight: 36
                SkyText {
                    id: t
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: -3
                    text: bar.numerals[index] ?? (index + 1)
                    font.family: Theme.titleFont
                    font.pixelSize: 19
                    color: parent.cur ? "#FFFFFF" : (nm.containsMouse ? Theme.text : Theme.textDim)
                    scale: nm.containsMouse && !parent.cur ? 1.12 : 1
                    Behavior on scale { NumberAnimation { duration: 120 } }
                    Behavior on color { ColorAnimation { duration: 150 } }
                }
                Rectangle {
                    width: 6; height: 6; rotation: 45
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    color: Theme.accent
                    opacity: parent.cur ? 1 : 0
                    scale: parent.cur ? 1 : 0.2
                    Behavior on opacity { NumberAnimation { duration: 200 } }
                    Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutBack } }
                }
                MouseArea { id: nm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: Bridge.switchDesktop(index) }
            }
        }
    }
    WheelHandler {
        onWheel: ev => {
            const n = Bridge.desktops.length;
            if (n < 2) return;
            Bridge.switchDesktop((Bridge.current + (ev.angleDelta.y < 0 ? 1 : n - 1)) % n);
        }
    }
}
