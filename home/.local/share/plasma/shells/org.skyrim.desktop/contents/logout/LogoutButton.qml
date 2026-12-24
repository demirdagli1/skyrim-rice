// Skyrim rice: diamond-framed action with a line icon and a serif label.
import QtQuick
import QtQuick.Layouts
import QtCore
import "timer.js" as AutoTriggerTimer

Item {
    id: btn
    property string iconName
    property string text
    signal clicked()
    Layout.alignment: Qt.AlignTop
    implicitWidth: 128
    implicitHeight: 140
    activeFocusOnTab: true
    readonly property bool lit: activeFocus || mouse.containsMouse
    readonly property string svg: ({
        "system-suspend": "ui-sleep", "system-suspend-hibernate": "ui-hibernate",
        "system-reboot": "ui-reboot", "system-reboot-update": "ui-reboot",
        "system-shutdown": "ui-power", "system-shutdown-update": "ui-power",
        "system-log-out": "ui-logout", "dialog-cancel": "ui-cancel" })[iconName] ?? "ui-cancel"

    Item {
        id: gem
        width: 78; height: 78
        anchors.horizontalCenter: parent.horizontalCenter
        Rectangle {
            anchors.centerIn: parent
            width: 56; height: 56; rotation: 45
            color: btn.lit ? "#2A3646" : "#CC0B1018"
            border.color: btn.lit ? "#E5E0D5" : "#8A9BB0"
            border.width: 1
            Behavior on color { ColorAnimation { duration: 140 } }
        }
        Rectangle {
            anchors.centerIn: parent
            width: 64; height: 64; rotation: 45
            color: "transparent"
            border.color: "#4A5666"; border.width: 1
            opacity: btn.lit ? 1 : 0.6
        }
        Image {
            anchors.centerIn: parent
            width: 30; height: 30
            sourceSize: Qt.size(60, 60)
            source: "file://" + StandardPaths.writableLocation(StandardPaths.HomeLocation).toString().replace("file://", "") + "/.local/share/skyrim-rice/assets/" + btn.svg + ".svg"
        }
        scale: mouse.pressed ? 0.94 : (btn.lit ? 1.06 : 1)
        Behavior on scale { NumberAnimation { duration: 120 } }
    }
    Text {
        anchors.top: gem.bottom
        anchors.topMargin: 14
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: btn.text.replace("&", "")
        font.family: "Cormorant Garamond"; font.pixelSize: 19; font.weight: Font.DemiBold
        color: btn.lit ? "#FFFFFF" : "#C9D3DE"
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: btn.clicked()
    }
    Keys.onReturnPressed: clicked()
    Keys.onEnterPressed: clicked()
    Keys.onSpacePressed: clicked()
    Keys.onPressed: (event) => {
        AutoTriggerTimer.cancelAutoTrigger();
        event.accepted = false;
    }
}
