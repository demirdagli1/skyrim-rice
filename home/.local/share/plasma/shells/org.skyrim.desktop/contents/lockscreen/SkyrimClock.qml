import QtQuick
import QtCore
import QtQuick.Layouts
import org.kde.plasma.plasma5support as P5Support

// Big Cinzel clock, Turkish date, silver divider with the emblem
ColumnLayout {
    id: clock
    property Item shadow
    spacing: 0
    readonly property string assets: "file://" + StandardPaths.writableLocation(StandardPaths.HomeLocation).toString().replace("file://", "") + "/.local/share/skyrim-rice/assets/"
    P5Support.DataSource {
        id: timeSource
        engine: "time"
        connectedSources: ["Local"]
        interval: 1000
    }
    readonly property date now: timeSource.data["Local"] ? timeSource.data["Local"]["DateTime"] : new Date()

    Text {
        Layout.alignment: Qt.AlignHCenter
        text: Qt.formatTime(clock.now, "HH:mm")
        font.family: "Cinzel"
        font.pixelSize: 104
        color: "#DCE3EA"
        style: Text.Raised; styleColor: "#A0000000"
    }
    Text {
        Layout.alignment: Qt.AlignHCenter
        Layout.topMargin: -14
        text: Qt.locale("en_GB").toString(clock.now, "dddd, d MMMM").toUpperCase()
        font.family: "Cinzel"
        font.pixelSize: 23
        font.letterSpacing: 4
        color: "#EDE8DD"
        style: Text.Raised; styleColor: "#90000000"
    }
    RowLayout {
        Layout.alignment: Qt.AlignHCenter
        Layout.topMargin: 8
        spacing: 12
        Rectangle { implicitWidth: 220; implicitHeight: 1
            gradient: Gradient { orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "transparent" } GradientStop { position: 1; color: "#B9C7D6" } } }
        Rectangle { implicitWidth: 6; implicitHeight: 6; rotation: 45; color: "#B9C7D6" }
        Image { source: clock.assets + "emblem.png"; sourceSize: Qt.size(40, 66) }
        Rectangle { implicitWidth: 6; implicitHeight: 6; rotation: 45; color: "#B9C7D6" }
        Rectangle { implicitWidth: 220; implicitHeight: 1
            gradient: Gradient { orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "#B9C7D6" } GradientStop { position: 1; color: "transparent" } } }
    }
}
