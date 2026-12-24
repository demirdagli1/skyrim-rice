import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower

// Pop-up panels above the bottom-right bar: sound, network, power, calendar
PanelWindow {
    id: win
    property string mode: ""          // "", "ses", "ag", "pil", "takvim"
    function toggle(m) { mode = mode === m ? "" : m }
    visible: mode !== ""
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "skyrim-popups"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: mode === "ag" ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    anchors { top: true; bottom: true; left: true; right: true }

    MouseArea { anchors.fill: parent; onClicked: win.mode = "" }

    Item {
        id: panel
        width: 360
        height: content.implicitHeight + 36
        anchors.right: parent.right; anchors.rightMargin: 12
        anchors.bottom: parent.bottom; anchors.bottomMargin: 72
        opacity: win.visible ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 140 } }
        MouseArea { anchors.fill: parent }
        SkyFrame { anchors.fill: parent; fillOpacity: 0.94 }

        ColumnLayout {
            id: content
            x: 18; y: 18
            width: parent.width - 36
            spacing: 10
            SkyTitle {
                Layout.alignment: Qt.AlignHCenter
                font.pixelSize: 19
                label: ({ ses: "Sound", ag: "Network", pil: "Power", takvim: Theme.locale.toString(cal.month, "MMMM yyyy") })[win.mode] ?? ""
            }
            Image { Layout.alignment: Qt.AlignHCenter; source: Theme.asset("divider-knot.svg"); sourceSize: Qt.size(240, 16) }
            Loader {
                Layout.fillWidth: true
                sourceComponent: ({ ses: soundPage, ag: netPage, pil: powerPage, takvim: calPage })[win.mode] ?? null
            }
        }
    }

    // ---------------------------------------------------------------- sound
    PwObjectTracker { objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource] }
    Component {
        id: soundPage
        ColumnLayout {
            spacing: 8
            readonly property var sink: Pipewire.defaultAudioSink
            readonly property var source: Pipewire.defaultAudioSource
            RowLayout {
                SkyText { text: "Speaker"; font.pixelSize: 16 }
                Item { Layout.fillWidth: true }
                SkyText { text: Math.round((sink?.audio?.volume ?? 0) * 100) + "%"; color: Theme.textDim }
                SkyButton { text: sink?.audio?.muted ? "Unmute" : "Mute"; pixelSize: 14
                            onClicked: if (sink?.audio) sink.audio.muted = !sink.audio.muted }
            }
            SkySlider { Layout.fillWidth: true; value: sink?.audio?.volume ?? 0; onMoved: v => { if (sink?.audio) sink.audio.volume = v } }
            RowLayout {
                Layout.topMargin: 6
                SkyText { text: "Microphone"; font.pixelSize: 16 }
                Item { Layout.fillWidth: true }
                SkyText { text: Math.round((source?.audio?.volume ?? 0) * 100) + "%"; color: Theme.textDim }
                SkyButton { text: source?.audio?.muted ? "Turn on" : "Turn off"; pixelSize: 14
                            onClicked: if (source?.audio) source.audio.muted = !source.audio.muted }
            }
            SkySlider { Layout.fillWidth: true; value: source?.audio?.volume ?? 0; onMoved: v => { if (source?.audio) source.audio.volume = v } }
            SkyText { Layout.topMargin: 6; text: "Output device"; font.pixelSize: 15; color: Theme.textDim }
            Repeater {
                model: Pipewire.nodes.values.filter(n => n.isSink && n.audio && !n.isStream)
                Item {
                    required property var modelData
                    Layout.fillWidth: true
                    implicitHeight: 30
                    readonly property bool cur: modelData.id === Pipewire.defaultAudioSink?.id
                    Rectangle { anchors.fill: parent; color: Qt.rgba(0.9, 0.88, 0.84, om.containsMouse ? 0.10 : 0) }
                    RowLayout {
                        anchors.fill: parent; anchors.leftMargin: 6
                        Diamond { on: parent.parent.cur; Layout.rightMargin: 4 }
                        SkyText { Layout.fillWidth: true; elide: Text.ElideRight; font.pixelSize: 15
                                  text: modelData.description || modelData.nickname || modelData.name }
                    }
                    MouseArea { id: om; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: Pipewire.preferredDefaultAudioSink = modelData }
                }
            }
            SkyButton { Layout.alignment: Qt.AlignRight; text: "Sound settings"; pixelSize: 14
                        onClicked: { Quickshell.execDetached(["kcmshell6", "kcm_pulseaudio"]); win.mode = "" } }
        }
    }

    // ---------------------------------------------------------------- network
    Component {
        id: netPage
        ColumnLayout {
            id: np
            spacing: 6
            property var nets: []
            property bool wifiOn: true
            property string asking: ""      // SSID waiting for a password
            property string status: ""
            Process {
                id: scan
                running: true
                command: ["sh", "-c", "nmcli -t radio wifi; nmcli -t -f IN-USE,SSID,SIGNAL,SECURITY dev wifi list --rescan auto"]
                stdout: StdioCollector { onStreamFinished: {
                    const lines = text.trim().split("\n");
                    np.wifiOn = lines.shift() === "enabled";
                    const seen = {}, out = [];
                    for (const l of lines) {
                        const p = l.split(":");
                        if (!p[1] || seen[p[1]]) continue;
                        seen[p[1]] = true;
                        out.push({ active: p[0] === "*", ssid: p[1], signal: +p[2], secure: !!p[3] });
                    }
                    np.nets = out;
                } }
            }
            Process {
                id: act
                stdout: StdioCollector { onStreamFinished: { np.status = text.trim().split("\n").pop(); scan.running = true } }
                stderr: StdioCollector { onStreamFinished: if (text.trim()) np.status = text.trim().split("\n").pop() }
            }
            function connect(ssid, pass) {
                status = "Connecting…";
                act.command = pass ? ["nmcli", "dev", "wifi", "connect", ssid, "password", pass] : ["nmcli", "dev", "wifi", "connect", ssid];
                act.running = true;
                asking = "";
            }
            RowLayout {
                SkyText { text: "Wi-Fi"; font.pixelSize: 16 }
                Item { Layout.fillWidth: true }
                SkyButton { text: np.wifiOn ? "Turn off" : "Turn on"; pixelSize: 14
                            onClicked: { act.command = ["nmcli", "radio", "wifi", np.wifiOn ? "off" : "on"]; act.running = true } }
            }
            Flickable {
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(netCol.implicitHeight, 300)
                contentHeight: netCol.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                ColumnLayout {
                    id: netCol
                    width: parent.width
                    spacing: 2
                    Repeater {
                        model: np.nets
                        ColumnLayout {
                            required property var modelData
                            Layout.fillWidth: true
                            spacing: 4
                            Item {
                                Layout.fillWidth: true
                                implicitHeight: 32
                                Rectangle { anchors.fill: parent; color: Qt.rgba(0.9, 0.88, 0.84, nm.containsMouse || modelData.active ? 0.10 : 0) }
                                RowLayout {
                                    anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
                                    Diamond { on: modelData.active; Layout.rightMargin: 4 }
                                    SkyText { Layout.fillWidth: true; elide: Text.ElideRight; text: modelData.ssid; font.pixelSize: 15 }
                                    SkyText { text: (modelData.secure ? "🔒︎ " : "") + modelData.signal + "%"; color: Theme.textDim; font.pixelSize: 13 }
                                }
                                MouseArea { id: nm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (modelData.active) return;
                                        // try saved credentials first; ask only for unknown secured networks
                                        if (modelData.secure) np.asking = modelData.ssid; else np.connect(modelData.ssid, "");
                                    } }
                            }
                            RowLayout {
                                visible: np.asking === modelData.ssid
                                Layout.fillWidth: true
                                SkyInput { id: pw; Layout.fillWidth: true; placeholder: "Password (leave empty if saved)" }
                                SkyButton { text: "Connect"; pixelSize: 14; onClicked: np.connect(modelData.ssid, pw.text) }
                            }
                        }
                    }
                }
            }
            SkyText { visible: np.status !== ""; text: np.status; color: Theme.textDim; font.pixelSize: 13; wrapMode: Text.Wrap; Layout.fillWidth: true }
            RowLayout {
                SkyButton { text: "Refresh"; pixelSize: 14; onClicked: scan.running = true }
                Item { Layout.fillWidth: true }
                SkyButton { text: "Network settings"; pixelSize: 14
                            onClicked: { Quickshell.execDetached(["kcmshell6", "kcm_networkmanagement"]); win.mode = "" } }
            }
        }
    }

    // ---------------------------------------------------------------- power
    Component {
        id: powerPage
        ColumnLayout {
            id: pp
            spacing: 8
            readonly property var dev: UPower.displayDevice
            function hm(s) { if (!(s > 0)) return ""; const h = Math.floor(s / 3600), m = Math.round((s % 3600) / 60); return (h ? h + " h " : "") + m + " min" }
            property int bri: 0
            property int briMax: 1
            Process {
                id: briRead; running: true
                command: ["sh", "-c", "B=/org/kde/Solid/PowerManagement/Actions/BrightnessControl; S=org.kde.Solid.PowerManagement; qdbus-qt6 $S $B brightness; qdbus-qt6 $S $B brightnessMax"]
                stdout: StdioCollector { onStreamFinished: { const v = text.trim().split("\n"); pp.bri = +v[0]; pp.briMax = +v[1] || 1 } }
            }
            function setBri(v) {
                pp.bri = Math.max(1, Math.round(v * pp.briMax));
                Quickshell.execDetached(["qdbus-qt6", "org.kde.Solid.PowerManagement",
                    "/org/kde/Solid/PowerManagement/Actions/BrightnessControl", "setBrightness", String(pp.bri)]);
            }
            RowLayout {
                SkyText { text: "Battery"; font.pixelSize: 16 }
                Item { Layout.fillWidth: true }
                SkyText { font.pixelSize: 16
                    text: Math.round((pp.dev?.percentage ?? 0) * 100) + "%  ·  " + ({
                        [UPowerDeviceState.Charging]: "Charging", [UPowerDeviceState.Discharging]: "On battery",
                        [UPowerDeviceState.FullyCharged]: "Full", [UPowerDeviceState.PendingCharge]: "Waiting to charge"
                    })[pp.dev?.state] ?? "Plugged in" }
            }
            Item {
                Layout.fillWidth: true; implicitHeight: 6
                Rectangle { anchors.fill: parent; color: Theme.line; opacity: 0.3 }
                Rectangle { height: parent.height; width: parent.width * (pp.dev?.percentage ?? 0); color: Theme.accent }
            }
            SkyText {
                visible: text !== ""
                color: Theme.textDim; font.pixelSize: 14
                text: pp.dev?.state === UPowerDeviceState.Charging ? (pp.hm(pp.dev.timeToFull) ? "Full in " + pp.hm(pp.dev.timeToFull) : "")
                    : (pp.hm(pp.dev?.timeToEmpty) ? "Left: " + pp.hm(pp.dev.timeToEmpty) : "")
            }
            SkyText { Layout.topMargin: 6; text: "Power mode  (scroll on the battery icon to change)"; font.pixelSize: 15; color: Theme.textDim }
            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                Repeater {
                    model: [[PowerProfile.PowerSaver, "Saver"], [PowerProfile.Balanced, "Balanced"], [PowerProfile.Performance, "Performance"]]
                    Item {
                        required property var modelData
                        Layout.fillWidth: true
                        implicitHeight: 34
                        visible: modelData[0] !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile
                        readonly property bool cur: PowerProfiles.profile === modelData[0]
                        Rectangle { anchors.fill: parent; color: parent.cur ? Qt.rgba(0.9, 0.88, 0.84, 0.16) : Qt.rgba(0.04, 0.06, 0.09, 0.6)
                                    border.color: parent.cur ? Theme.accent : Theme.line; border.width: 1 }
                        SkyText { anchors.centerIn: parent; text: modelData[1]; font.pixelSize: 15; color: parent.cur ? "#FFFFFF" : Theme.text }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: PowerProfiles.profile = modelData[0] }
                    }
                }
            }
            RowLayout {
                Layout.topMargin: 6
                SkyText { text: "Brightness"; font.pixelSize: 16 }
                Item { Layout.fillWidth: true }
                SkyText { text: Math.round(100 * pp.bri / pp.briMax) + "%"; color: Theme.textDim }
            }
            SkySlider { Layout.fillWidth: true; value: pp.bri / pp.briMax; onMoved: v => pp.setBri(v) }
            GridLayout {
                Layout.topMargin: 6
                Layout.fillWidth: true
                columns: 2
                rowSpacing: 6
                columnSpacing: 6
                uniformCellWidths: true
                Repeater {
                    model: [
                        { label: "Night mode", on: Toggles.nightOn, act: () => Toggles.toggleNight(), show: Toggles.nightAvailable },
                        { label: "Stay awake", on: Toggles.awake, act: () => Toggles.toggleAwake(), show: true },
                        { label: "Silent", on: Toggles.dnd, act: () => Toggles.toggleDnd(), show: true },
                        { label: "Live wallpaper", on: Toggles.live !== "", act: () => Toggles.cycleLive(), show: true }
                    ]
                    Item {
                        required property var modelData
                        Layout.fillWidth: true
                        implicitHeight: 34
                        visible: modelData.show
                        Rectangle { anchors.fill: parent; color: modelData.on ? Qt.rgba(0.9, 0.88, 0.84, 0.16) : Qt.rgba(0.04, 0.06, 0.09, 0.6)
                                    border.color: modelData.on ? Theme.accent : Theme.line; border.width: 1 }
                        Row {
                            anchors.centerIn: parent
                            spacing: 8
                            Diamond { anchors.verticalCenter: parent.verticalCenter; size: 7; on: modelData.on }
                            SkyText { text: modelData.label; font.pixelSize: 15; color: modelData.on ? "#FFFFFF" : Theme.text }
                        }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: modelData.act() }
                    }
                }
            }
            SkyButton { Layout.alignment: Qt.AlignRight; text: "Power settings"; pixelSize: 14
                        onClicked: { Quickshell.execDetached(["kcmshell6", "kcm_powerdevilprofilesconfig"]); win.mode = "" } }
        }
    }

    // ---------------------------------------------------------------- calendar
    QtObject {
        id: cal
        property date month: new Date(new Date().getFullYear(), new Date().getMonth(), 1)
        function shift(n) { month = new Date(month.getFullYear(), month.getMonth() + n, 1) }
    }
    onModeChanged: if (mode === "takvim") cal.month = new Date(new Date().getFullYear(), new Date().getMonth(), 1)
    Component {
        id: calPage
        ColumnLayout {
            spacing: 6
            readonly property var today: new Date()
            // Monday-first grid of 42 days
            readonly property var days: {
                const first = cal.month, lead = (first.getDay() + 6) % 7, out = [];
                for (let i = 0; i < 42; i++) out.push(new Date(first.getFullYear(), first.getMonth(), 1 - lead + i));
                return out;
            }
            RowLayout {
                SkyButton { text: "‹"; onClicked: cal.shift(-1) }
                Item { Layout.fillWidth: true }
                SkyButton { text: "Today"; pixelSize: 14; onClicked: cal.month = new Date(today.getFullYear(), today.getMonth(), 1) }
                Item { Layout.fillWidth: true }
                SkyButton { text: "›"; onClicked: cal.shift(1) }
            }
            GridLayout {
                columns: 7
                columnSpacing: 0; rowSpacing: 0
                Layout.fillWidth: true
                Repeater {
                    model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
                    SkyText { required property string modelData; Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter
                              text: modelData; font.family: Theme.titleFont; font.pixelSize: 13; color: Theme.textDim }
                }
                Repeater {
                    model: days
                    Item {
                        required property var modelData
                        Layout.fillWidth: true
                        implicitHeight: 36
                        readonly property bool inMonth: modelData.getMonth() === cal.month.getMonth()
                        readonly property bool isToday: modelData.toDateString() === today.toDateString()
                        Rectangle {
                            anchors.centerIn: parent; width: 30; height: 30; rotation: 45; scale: 0.8
                            visible: parent.isToday; color: "transparent"; border.color: Theme.accent; border.width: 1
                        }
                        SkyText {
                            anchors.centerIn: parent
                            text: modelData.getDate()
                            font.pixelSize: 16
                            color: parent.isToday ? "#FFFFFF" : (parent.inMonth ? Theme.text : Theme.textDim)
                            opacity: parent.inMonth ? 1 : 0.45
                        }
                    }
                }
            }
        }
    }
}
