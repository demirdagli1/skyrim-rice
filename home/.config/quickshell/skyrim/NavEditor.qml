import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Editor for the left quick-access column. Opens with a right-click on it.
PanelWindow {
    id: win
    property bool open: false
    visible: open
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "skyrim-nav-editor"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    anchors { top: true; bottom: true; left: true; right: true }

    readonly property var icons: ["icon-home.svg", "icon-projects.svg", "icon-university.svg", "icon-downloads.svg",
        "icon-documents.svg", "icon-games.svg", "music-note.svg", "dock-trash.svg", "dock-dolphin.svg",
        "dock-firefox.svg", "dock-discord.svg", "dock-steam.svg", "dock-konsole.svg", "dock-vscode.svg",
        "dock-settings.svg", "dock-spotify.svg", "dock-vlc.svg", "dock-blender.svg", "dock-ide.svg", "emblem.png"]

    property var draft: []
    property int pickingIcon: -1
    property bool pickingApp: false
    onPickingAppChanged: if (pickingApp) appSearch.focusInput()
    onOpenChanged: if (open) { draft = JSON.parse(JSON.stringify(NavConfig.entries)); pickingIcon = -1; pickingApp = false }

    function edit(i, key, value) { const d = draft.slice(); d[i] = Object.assign({}, d[i], { [key]: value }); draft = d }
    function move(i, by) {
        const j = i + by; if (j < 0 || j >= draft.length) return;
        const d = draft.slice(); [d[i], d[j]] = [d[j], d[i]]; draft = d;
    }
    function remove(i) { const d = draft.slice(); d.splice(i, 1); draft = d }
    function add(name, target, icon) { draft = draft.concat([{ name: name, icon: icon, target: target }]) }
    function shortPath(p) { const h = NavConfig.home; return p.startsWith(h) ? "~" + p.slice(h.length) : p }

    Process {
        id: pickDir
        command: ["kdialog", "--title", "Choose a folder", "--getexistingdirectory", NavConfig.home]
        stdout: StdioCollector { onStreamFinished: {
            const p = text.trim();
            if (p) win.add(p.split("/").pop(), win.shortPath(p), "icon-projects.svg");
        } }
    }

    MouseArea { anchors.fill: parent; onClicked: win.open = false }
    Rectangle { anchors.fill: parent; color: "#000000"; opacity: 0.35 }

    Item {
        id: panel
        width: 640; height: 600
        anchors.centerIn: parent
        MouseArea { anchors.fill: parent }
        SkyFrame { anchors.fill: parent; fillOpacity: 0.95 }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 10

            SkyTitle { Layout.alignment: Qt.AlignHCenter; label: "Quick Access"; font.pixelSize: 22 }
            SkyText { Layout.alignment: Qt.AlignHCenter; text: "A target can be a folder, file, web address or app. Click an icon to change it."
                      font.pixelSize: 14; color: Theme.textDim }
            Image { Layout.alignment: Qt.AlignHCenter; source: Theme.asset("divider-knot.svg"); sourceSize: Qt.size(280, 18) }

            ListView {
                id: rows
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: 6
                model: win.draft
                boundsBehavior: Flickable.StopAtBounds
                delegate: ColumnLayout {
                    id: row
                    required property var modelData
                    required property int index
                    width: rows.width
                    spacing: 4
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Item {
                            implicitWidth: 34; implicitHeight: 34
                            Rectangle { anchors.fill: parent; color: "transparent"; border.color: im.containsMouse ? Theme.silver : Theme.line; opacity: 0.8 }
                            NavIcon { anchors.centerIn: parent; entry: row.modelData; size: 26 }
                            MouseArea { id: im; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: win.pickingIcon = win.pickingIcon === row.index ? -1 : row.index }
                        }
                        SkyInput { Layout.preferredWidth: 150; text: row.modelData.name; placeholder: "Name"
                                   onTextChanged: if (text !== row.modelData.name) win.edit(row.index, "name", text) }
                        SkyInput { Layout.fillWidth: true; text: row.modelData.target; placeholder: "~/folder or https://…"
                                   onTextChanged: if (text !== row.modelData.target) win.edit(row.index, "target", text) }
                        SkyButton { text: "▲"; pixelSize: 12; onClicked: win.move(row.index, -1) }
                        SkyButton { text: "▼"; pixelSize: 12; onClicked: win.move(row.index, 1) }
                        SkyButton { text: "✕"; pixelSize: 13; onClicked: win.remove(row.index) }
                    }
                    Flow {
                        visible: win.pickingIcon === row.index
                        Layout.fillWidth: true
                        Layout.leftMargin: 42
                        spacing: 6
                        // apps can go back to their own icon
                        Item {
                            visible: (row.modelData.target ?? "").startsWith("app:")
                            width: 32; height: 32
                            Rectangle { anchors.fill: parent; color: Qt.rgba(0.9, 0.88, 0.84, om.containsMouse ? 0.14 : 0) }
                            AppIcon { anchors.centerIn: parent; size: 24; desktopFile: (row.modelData.target ?? "").slice(4) }
                            MouseArea { id: om; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: { win.edit(row.index, "icon", ""); win.pickingIcon = -1 } }
                        }
                        Repeater {
                            model: win.icons
                            Item {
                                required property string modelData
                                width: 32; height: 32
                                Rectangle { anchors.fill: parent; color: Qt.rgba(0.9, 0.88, 0.84, pm.containsMouse ? 0.14 : 0) }
                                Image { anchors.centerIn: parent; source: Theme.asset(parent.modelData); sourceSize: Qt.size(24, 24) }
                                MouseArea { id: pm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                            onClicked: { win.edit(row.index, "icon", parent.modelData); win.pickingIcon = -1 } }
                            }
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                SkyButton { text: "+ Folder"; onClicked: pickDir.running = true }
                SkyButton { text: "+ Link"; onClicked: win.add("New", "https://", "dock-firefox.svg") }
                SkyButton { text: "+ App"; onClicked: { appSearch.text = ""; win.pickingApp = true } }
                Item { Layout.fillWidth: true }
                SkyButton { text: "Cancel"; onClicked: win.open = false }
                SkyButton { text: "Save"; onClicked: { NavConfig.save(win.draft); win.open = false } }
            }
        }

        // ---- app picker: search the installed applications
        Item {
            anchors.fill: parent
            visible: win.pickingApp
            MouseArea { anchors.fill: parent }
            Rectangle { anchors.fill: parent; color: Theme.fill }
            SkyFrame { anchors.fill: parent; fillOpacity: 1 }
            readonly property var apps: {
                const q = appSearch.text.trim().toLowerCase();
                return DesktopEntries.applications.values
                    .filter(a => !a.noDisplay && (!q || a.name.toLowerCase().includes(q) || (a.genericName ?? "").toLowerCase().includes(q)))
                    .sort((a, b) => a.name.localeCompare(b.name, "en"));
            }
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 10
                SkyTitle { Layout.alignment: Qt.AlignHCenter; label: "Add App"; font.pixelSize: 22 }
                SkyInput {
                    id: appSearch
                    Layout.fillWidth: true
                    placeholder: "Search…"
                }
                ListView {
                    id: appList
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 2
                    boundsBehavior: Flickable.StopAtBounds
                    model: parent.parent.apps
                    delegate: Item {
                        id: ar
                        required property var modelData
                        width: appList.width; height: 40
                        Rectangle { anchors.fill: parent; color: Qt.rgba(0.9, 0.88, 0.84, am.containsMouse ? 0.12 : 0)
                                    border.color: am.containsMouse ? Theme.line : "transparent"; border.width: 1 }
                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            x: 10
                            spacing: 12
                            AppIcon { anchors.verticalCenter: parent.verticalCenter; size: 26; desktopFile: ar.modelData.id }
                            SkyText { anchors.verticalCenter: parent.verticalCenter; text: ar.modelData.name; font.pixelSize: 17 }
                            SkyText { anchors.verticalCenter: parent.verticalCenter; text: ar.modelData.genericName ?? ""
                                      font.pixelSize: 14; color: Theme.textDim }
                        }
                        MouseArea {
                            id: am
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: { win.add(ar.modelData.name, "app:" + ar.modelData.id, ""); win.pickingApp = false }
                        }
                    }
                }
                RowLayout {
                    Layout.fillWidth: true
                    SkyText { text: appList.count + " apps"; font.pixelSize: 14; color: Theme.textDim }
                    Item { Layout.fillWidth: true }
                    SkyButton { text: "Back"; onClicked: win.pickingApp = false }
                }
            }
        }
    }
}
