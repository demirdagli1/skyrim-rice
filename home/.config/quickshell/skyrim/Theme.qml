pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    readonly property string assets: Quickshell.env("HOME") + "/.local/share/skyrim-rice/assets/"
    function asset(name) { return "file://" + assets + name }

    // Palette: cold silver on dark slate
    readonly property color text: "#E5E0D5"
    readonly property color textDim: "#A9B4C0"
    readonly property color silver: "#B9C7D6"
    readonly property color line: "#8A9BB0"
    readonly property color fill: "#0B1018"
    // the one warm colour: only for what is selected, active or filling up
    readonly property color accent: "#C9A96E"
    readonly property real fillOpacity: 0.38

    readonly property bool preview: Quickshell.env("SKYRIM_PREVIEW") === "1"

    readonly property string titleFont: "Cinzel"
    readonly property string bodyFont: "Cormorant Garamond"

    readonly property var locale: Qt.locale("en_GB")

    // Weather location (Open-Meteo), from ~/.config/skyrim-rice/location.json:
    //   { "city": "Oslo", "lat": 59.91, "lon": 10.75 }
    // Oslo is used until that file exists.
    readonly property var _loc: { try { return JSON.parse(locFile.text()) } catch (e) { return {} } }
    readonly property string city: _loc.city ?? "Oslo"
    readonly property real lat: _loc.lat ?? 59.91
    readonly property real lon: _loc.lon ?? 10.75
    FileView {
        id: locFile
        path: Quickshell.env("HOME") + "/.config/skyrim-rice/location.json"
        blockLoading: true
        printErrors: false
    }
}
