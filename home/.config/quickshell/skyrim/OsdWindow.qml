import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

// Shows the power mode or volume briefly while the wheel turns
PanelWindow {
    id: win
    WlrLayershell.namespace: "skyrim-osd"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    anchors { bottom: true; right: true }
    margins { bottom: 70; right: 16 }
    implicitWidth: 300; implicitHeight: 96
    mask: Region {}
    property bool on: false
    visible: box.opacity > 0
    Connections { target: Osd; function onSerialChanged() { win.on = true; hide.restart() } }
    Timer { id: hide; interval: 1300; onTriggered: win.on = false }

    Item {
        id: box
        anchors.fill: parent
        opacity: win.on ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: win.on ? 120 : 400 } }
        transform: Translate { y: win.on ? 0 : 10; Behavior on y { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } } }
        SkyFrame { anchors.fill: parent; fillOpacity: 0.9 }
        ColumnLayout {
            anchors.centerIn: parent
            width: parent.width - 36
            spacing: 10
            SkyTitle { Layout.alignment: Qt.AlignHCenter; label: Osd.title; font.pixelSize: 15; color: Theme.textDim }
            // stepped: one diamond per mode, the current one lit and named
            RowLayout {
                visible: Osd.labels.length > 0
                Layout.alignment: Qt.AlignHCenter
                spacing: 22
                Repeater {
                    model: Osd.labels
                    ColumnLayout {
                        required property string modelData
                        required property int index
                        readonly property bool cur: index === Osd.index
                        spacing: 6
                        Diamond { Layout.alignment: Qt.AlignHCenter; on: parent.cur; size: parent.cur ? 11 : 8
                                  Behavior on size { NumberAnimation { duration: 150 } } }
                        SkyText { Layout.alignment: Qt.AlignHCenter; text: modelData; font.pixelSize: parent.cur ? 17 : 14
                                  color: parent.cur ? Theme.accent : Theme.textDim
                                  Behavior on font.pixelSize { NumberAnimation { duration: 150 } } }
                    }
                }
            }
            // level: a bar with the percentage
            RowLayout {
                visible: Osd.labels.length === 0
                Layout.fillWidth: true
                spacing: 10
                Item {
                    Layout.fillWidth: true; implicitHeight: 4
                    Rectangle { anchors.fill: parent; color: Theme.line; opacity: 0.35 }
                    Rectangle { height: parent.height; width: parent.width * Osd.value; color: Theme.accent
                                Behavior on width { NumberAnimation { duration: 90 } } }
                }
                SkyText { text: Math.round(Osd.value * 100) + "%"; font.pixelSize: 16 }
            }
        }
    }
}
