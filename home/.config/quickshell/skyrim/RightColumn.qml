import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

// Clock, weather and system monitor stacked on the right
DesktopWidget {
    WlrLayershell.namespace: "skyrim-right"
    anchors { top: true; right: true }
    margins { top: 56; right: 28 }
    implicitWidth: 270
    implicitHeight: col.implicitHeight
    mask: Region {}

    SystemClock { id: clock; precision: SystemClock.Minutes }

    ColumnLayout {
        id: col
        width: parent.width
        spacing: 6

        // ---- clock
        SkyText {
            Layout.alignment: Qt.AlignRight
            text: Qt.formatTime(clock.date, "HH:mm")
            font.family: Theme.titleFont
            font.pixelSize: 72
            color: "#DCE3EA"
        }
        SkyTitle {
            Layout.alignment: Qt.AlignRight
            Layout.topMargin: -10
            label: Theme.locale.toString(clock.date, "dddd, d MMMM")
            font.pixelSize: 17
        }
        Image {
            Layout.alignment: Qt.AlignHCenter
            source: Theme.asset("divider-knot.svg")
            sourceSize: Qt.size(240, 18)
        }

        // ---- weather
        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: 10
            spacing: 12
            visible: Weather.ready
            Image {
                source: Theme.asset(Weather.icon)
                sourceSize: Qt.size(60, 60)
                Layout.alignment: Qt.AlignVCenter
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                SkyText { Layout.alignment: Qt.AlignHCenter; text: Weather.temp + "°C"; font.family: Theme.titleFont; font.pixelSize: 34 }
                SkyText { Layout.alignment: Qt.AlignHCenter; text: Weather.condition; font.pixelSize: 21 }
                SkyText { Layout.alignment: Qt.AlignHCenter; text: "High " + Weather.high + "°   Low " + Weather.low + "°"; font.pixelSize: 17; color: Theme.textDim }
            }
        }
        SkyText {
            Layout.alignment: Qt.AlignRight
            visible: Weather.ready
            text: "— " + Theme.city + " —"
            font.pixelSize: 17
            color: Theme.textDim
        }

        // ---- system monitor
        Item {
            Layout.fillWidth: true
            Layout.topMargin: 22
            implicitHeight: mon.implicitHeight + 28
            SkyFrame { anchors.fill: parent }
            ColumnLayout {
                id: mon
                x: 14; y: 12
                width: parent.width - 28
                spacing: 6
                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 8
                    Image { source: Theme.asset("emblem.png"); sourceSize: Qt.size(14, 23) }
                    SkyTitle { label: "System Monitor"; font.pixelSize: 17 }
                }
                Repeater {
                    model: [
                        { label: "CPU",    value: () => SysStats.cpu + "%",                                             temp: () => SysStats.cpuTemp, hist: () => SysStats.cpuHist },
                        { label: "GPU",    value: () => SysStats.gpuTemp < 0 ? "asleep" : SysStats.gpu + "%",             temp: () => SysStats.gpuTemp, hist: () => SysStats.gpuHist },
                        { label: "MEMORY", value: () => SysStats.gib(SysStats.ramUsed) + " / " + SysStats.gib(SysStats.ramTotal),   temp: () => SysStats.ramTemp, hist: () => SysStats.ramHist },
                        { label: "DISK",   value: () => SysStats.gib(SysStats.diskUsed) + " / " + SysStats.gib(SysStats.diskTotal), temp: () => SysStats.ssdTemp, hist: () => SysStats.diskHist }
                    ]
                    ColumnLayout {
                        required property var modelData
                        Layout.fillWidth: true
                        spacing: 0
                        RowLayout {
                            Layout.fillWidth: true
                            SkyText { text: modelData.label; font.pixelSize: 19; font.weight: Font.DemiBold }
                            Item { Layout.fillWidth: true }
                            SkyText { text: modelData.value(); font.pixelSize: 19 }
                            // temperature, warm accent colour once it runs hot
                            SkyText {
                                readonly property int t: modelData.temp()
                                visible: t >= 0
                                text: t + "°"
                                font.pixelSize: 17
                                Layout.preferredWidth: 34
                                horizontalAlignment: Text.AlignRight
                                color: t >= 80 ? Theme.accent : Theme.textDim
                            }
                        }
                        Sparkline {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 18
                            values: modelData.hist()
                        }
                    }
                }
            }
        }
    }
}
