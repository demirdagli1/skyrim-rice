import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Services.SystemTray
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower

// Bottom-right: tray, network, volume, battery, date and time
BarWindow {
    id: bar
    required property var popups
    WlrLayershell.namespace: "skyrim-bar-right"
    anchors.right: true
    barWidth: row.implicitWidth + 64
    pinned: popups.mode !== ""

    SystemClock { id: clock; precision: SystemClock.Minutes }
    readonly property var sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: [bar.sink] }

    property string net: "offline"
    Process {
        id: netProc
        command: ["sh", "-c", "nmcli -t -f TYPE,STATE device | grep ':connected$' | head -1 | cut -d: -f1"]
        stdout: StdioCollector { onStreamFinished: {
            const t = text.trim();
            bar.net = t === "wifi" ? "wifi" : (t === "ethernet" ? "ethernet" : "offline");
        } }
    }
    Timer { interval: 8000; running: true; repeat: true; triggeredOnStart: true; onTriggered: netProc.running = true }

    component Hot: Item {
        id: h
        property string icon
        property string label: ""
        signal clicked()
        signal wheel(int dy)
        implicitWidth: lay.implicitWidth; implicitHeight: 30
        RowLayout {
            id: lay
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            Image { source: Theme.asset(h.icon); sourceSize: Qt.size(20, 20)
                    scale: hm.containsMouse ? 1.15 : 1; Behavior on scale { NumberAnimation { duration: 120 } } }
            SkyText { visible: h.label !== ""; text: h.label; font.pixelSize: 16 }
        }
        MouseArea { id: hm; anchors.fill: parent; anchors.margins: -4; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: h.clicked(); onWheel: ev => h.wheel(ev.angleDelta.y) }
    }

    BarFrame { anchors.fill: parent }
    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 14

        Repeater {
            model: SystemTray.items
            Image {
                id: ti
                required property var modelData
                source: modelData.icon
                sourceSize: Qt.size(20, 20)
                Layout.preferredWidth: 20; Layout.preferredHeight: 20
                opacity: tm.containsMouse ? 1 : 0.8
                MouseArea {
                    id: tm
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    onClicked: ev => {
                        const it = ti.modelData;
                        if (ev.button === Qt.MiddleButton) it.secondaryActivate();
                        else if (ev.button === Qt.RightButton || it.onlyMenu) {
                            if (it.hasMenu) it.display(bar, ti.mapToItem(null, 0, 0).x, 0);
                        } else it.activate();
                    }
                }
            }
        }
        Hot {
            // region screenshot; stays out of the global shortcuts
            icon: "ui-camera.svg"
            onClicked: Quickshell.execDetached(["spectacle", "-r"])
        }
        Hot {
            visible: Toggles.dnd
            icon: "ui-dnd.svg"
            onClicked: Toggles.toggleDnd()
        }
        Hot {
            icon: "ui-" + bar.net + ".svg"
            onClicked: bar.popups.toggle("ag")
        }
        Hot {
            icon: bar.sink?.audio?.muted ? "ui-mute.svg" : "ui-volume.svg"
            label: bar.sink?.audio ? Math.round(bar.sink.audio.volume * 100) + "%" : ""
            onClicked: bar.popups.toggle("ses")
            onWheel: dy => {
                const a = bar.sink?.audio;
                if (!a) return;
                a.volume = Math.max(0, Math.min(1, a.volume + (dy > 0 ? 0.05 : -0.05)));
            }
        }
        Hot {
            visible: UPower.displayDevice?.isLaptopBattery ?? false
            icon: "ui-battery.svg"
            label: Math.round((UPower.displayDevice?.percentage ?? 0) * 100) + "%"
                   + (UPower.displayDevice?.state === UPowerDeviceState.Charging ? " ⚡" : "")
            onClicked: bar.popups.toggle("pil")
            // wheel cycles the power mode
            onWheel: dy => {
                const order = [PowerProfile.PowerSaver, PowerProfile.Balanced].concat(PowerProfiles.hasPerformanceProfile ? [PowerProfile.Performance] : []);
                const i = order.indexOf(PowerProfiles.profile);
                const j = Math.max(0, Math.min(order.length - 1, i + (dy > 0 ? 1 : -1)));
                PowerProfiles.profile = order[j];
                Osd.steps("Power mode", ["Saver", "Balanced", "Performance"].slice(0, order.length), j);
            }
        }
        Rectangle { width: 1; height: 26; color: Theme.line; opacity: 0.5 }
        SkyTitle {
            label: Theme.locale.toString(clock.date, "ddd d MMM") + "   " + Qt.formatTime(clock.date, "HH:mm")
            font.pixelSize: 16
            MouseArea { anchors.fill: parent; anchors.margins: -6; cursorShape: Qt.PointingHandCursor; onClicked: bar.popups.toggle("takvim") }
        }
    }
}
