import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland

// App launcher opened by Meta or the dragon button. Click outside or Esc closes it.
PanelWindow {
    id: win
    property bool open: false
    visible: open
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "skyrim-launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    anchors { top: true; bottom: true; left: true; right: true }

    Connections {
        target: Bridge
        function onLauncherToggled() { win.open = !win.open }
    }
    onOpenChanged: {
        Bridge.launcherOpen = open;
        if (open) { expanded = ""; search.text = ""; rebuild(); search.forceActiveFocus(); Qt.callLater(list.positionViewAtBeginning) }
    }

    readonly property var favorites: ["org.mozilla.firefox", "org.kde.dolphin", "org.kde.konsole",
        "com.discordapp.Discord", "steam", "com.microsoft.VSCode", "org.kde.kwrite", "systemsettings"]

    readonly property var groupNames: [
        ["AudioVideo", "Multimedia"], ["Development", "Development"], ["Education", "Education & Science"],
        ["Game", "Games"], ["Graphics", "Graphics"], ["Network", "Internet"], ["Office", "Office"],
        ["Settings", "Settings"], ["System", "System"], ["Utility", "Utilities"]]
    function groupOf(e) {
        const c = e.categories;
        if (c.includes("Settings")) return "Settings";
        if (c.includes("Science")) return "Education & Science";
        if (c.includes("Audio") || c.includes("Video")) return "Multimedia";
        for (const g of groupNames) if (c.includes(g[0])) return g[1];
        return "Other";
    }
    readonly property var allApps: DesktopEntries.applications.values
        .filter(e => !e.noDisplay)
        .sort((x, y) => x.name.localeCompare(y.name, "en"))
    // { groupName: [entry ids] }
    readonly property var grouped: {
        const g = {};
        for (const e of allApps) { const k = groupOf(e); (g[k] = g[k] || []).push(e.id); }
        return g;
    }
    readonly property var groupOrder: groupNames.map(g => g[1]).concat(["Other"]).filter(n => grouped[n])
    property string expanded: ""

    ListModel { id: rowsModel }   // rows: { kind: "group"|"app", key }

    function rebuild() {
        rowsModel.clear();
        const q = search.text.trim().toLowerCase();
        if (q) {
            const hits = allApps.filter(e => (e.name + " " + e.genericName + " " + e.keywords.join(" ")).toLowerCase().includes(q));
            hits.sort((x, y) => (y.name.toLowerCase().startsWith(q) ? 1 : 0) - (x.name.toLowerCase().startsWith(q) ? 1 : 0));
            for (const e of hits) rowsModel.append({ kind: "app", key: e.id });
        } else {
            for (const g of groupOrder) {
                rowsModel.append({ kind: "group", key: g });
                if (g === expanded) for (const id of grouped[g]) rowsModel.append({ kind: "app", key: id });
            }
        }
        list.currentIndex = 0;
    }
    // open or close one category in place, so its apps slide in under the header
    function toggleGroup(name) {
        const close = (g) => {
            const at = groupOrder.indexOf(g);
            rowsModel.remove(at + 1, grouped[g].length);
        };
        if (expanded) close(expanded);
        if (expanded === name) { expanded = ""; return; }
        expanded = name;
        const at = groupOrder.indexOf(name);
        grouped[name].forEach((id, i) => rowsModel.insert(at + 1 + i, { kind: "app", key: id }));
        list.currentIndex = at;
        list.positionViewAtIndex(at, ListView.Beginning);
    }
    function activateRow(i) {
        const r = rowsModel.get(i);
        if (!r) return;
        if (r.kind === "group") toggleGroup(r.key); else run(DesktopEntries.byId(r.key));
    }

    function run(entry) { if (entry) { entry.execute(); win.open = false } }

    MouseArea { anchors.fill: parent; onClicked: win.open = false }

    Item {
        id: panel
        x: 10; width: 400; height: 560
        y: win.open ? parent.height - height - 70 : parent.height - height - 40
        opacity: win.open ? 1 : 0
        Behavior on y { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 150 } }
        MouseArea { anchors.fill: parent }   // swallow clicks inside

        SkyFrame { anchors.fill: parent; fillOpacity: 0.93 }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 10

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 10
                Image { source: Theme.asset("emblem.png"); sourceSize: Qt.size(17, 28) }
                SkyText { text: (Quickshell.env("USER") || "").toUpperCase(); font.family: Theme.titleFont; font.pixelSize: 20; font.letterSpacing: 3 }
            }
            Image { Layout.alignment: Qt.AlignHCenter; source: Theme.asset("divider-knot.svg"); sourceSize: Qt.size(260, 18) }

            // search
            Item {
                Layout.fillWidth: true
                implicitHeight: 36
                Rectangle { anchors.fill: parent; color: "#0B0E14"; border.color: Theme.line; border.width: 1 }
                TextInput {
                    id: search
                    anchors.fill: parent
                    anchors.leftMargin: 12; anchors.rightMargin: 12
                    verticalAlignment: TextInput.AlignVCenter
                    color: Theme.text
                    font.family: Theme.bodyFont
                    font.pixelSize: 18
                    font.weight: Font.DemiBold
                    selectionColor: "#405060"
                    onTextChanged: win.rebuild()
                    Keys.onEscapePressed: win.open = false
                    Keys.onDownPressed: list.incrementCurrentIndex()
                    Keys.onUpPressed: list.decrementCurrentIndex()
                    Keys.onReturnPressed: win.activateRow(list.currentIndex)
                    Keys.onEnterPressed: win.activateRow(list.currentIndex)
                    SkyText {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !search.text
                        text: "Search…"
                        color: Theme.textDim
                        font.pixelSize: 18
                        font.italic: true
                    }
                }
            }

            // favorites (only when not searching)
            Row {
                visible: search.text === ""
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredHeight: 40
                Layout.fillHeight: false
                spacing: 10
                Repeater {
                    // touching applications.values makes this refresh once entries load
                    model: DesktopEntries.applications.values.length, win.favorites.map(id => DesktopEntries.byId(id)).filter(e => e)
                    Item {
                        required property var modelData
                        width: 38; height: 38
                        AppIcon {
                            anchors.centerIn: parent
                            size: 32
                            desktopFile: parent.modelData.id
                            scale: fm.containsMouse ? 1.18 : 1
                            Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutBack } }
                        }
                        MouseArea { id: fm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: win.run(parent.modelData) }
                    }
                }
            }
            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.line; opacity: 0.4 }

            // categories (or search results); scrolls with the wheel
            ListView {
                id: list
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: rowsModel
                boundsBehavior: Flickable.StopAtBounds
                highlightMoveDuration: 90
                add: Transition {
                    NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 200 }
                    NumberAnimation { property: "x"; from: -14; to: 0; duration: 200; easing.type: Easing.OutCubic }
                }
                remove: Transition { NumberAnimation { property: "opacity"; to: 0; duration: 120 } }
                displaced: Transition { NumberAnimation { property: "y"; duration: 200; easing.type: Easing.OutCubic } }
                highlight: Item {
                    Rectangle { anchors.fill: parent; color: Qt.rgba(0.9, 0.88, 0.84, 0.10) }
                    Rectangle { width: parent.width; height: 1; color: Theme.line }
                    Rectangle { width: parent.width; height: 1; anchors.bottom: parent.bottom; color: Theme.line }
                    Rectangle { width: 2; height: parent.height; color: Theme.accent }
                }
                delegate: Item {
                    id: row
                    required property string kind
                    required property string key
                    required property int index
                    readonly property bool isGroup: kind === "group"
                    readonly property var entry: isGroup ? null : DesktopEntries.byId(key)
                    readonly property bool open: isGroup && win.expanded === key
                    width: list.width; height: isGroup ? 40 : 36
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: row.isGroup || search.text ? 8 : 30
                        spacing: 12
                        Diamond { visible: row.isGroup; on: row.open; Layout.leftMargin: 4; Layout.rightMargin: 2 }
                        AppIcon { visible: !row.isGroup; size: 24; desktopFile: row.key }
                        SkyTitle {
                            visible: row.isGroup
                            Layout.fillWidth: true
                            label: row.key
                            font.pixelSize: 16
                            color: row.ListView.isCurrentItem || row.open ? "#FFFFFF" : Theme.text
                        }
                        SkyText {
                            visible: !row.isGroup
                            Layout.fillWidth: true
                            text: row.entry?.name ?? row.key
                            elide: Text.ElideRight
                            font.pixelSize: 17
                            color: row.ListView.isCurrentItem || row.open ? "#FFFFFF" : Theme.text
                        }
                        SkyText {
                            visible: row.isGroup
                            text: (win.grouped[row.key]?.length ?? 0)
                            font.pixelSize: 14; color: Theme.textDim
                        }
                        SkyText {
                            text: "›"; font.pixelSize: 22; color: Theme.silver
                            visible: row.isGroup || row.ListView.isCurrentItem
                            rotation: row.open ? 90 : 0
                            Behavior on rotation { NumberAnimation { duration: 180 } }
                            Layout.rightMargin: 8
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: list.currentIndex = row.index
                        onClicked: win.activateRow(row.index)
                    }
                }
            }

            // session: lock now; the others open the logout screen to confirm
            Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.line; opacity: 0.5 }
            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                Repeater {
                    model: [
                        { icon: "ui-lock", label: "Lock", cmd: ["qdbus-qt6", "org.freedesktop.ScreenSaver", "/ScreenSaver", "org.freedesktop.ScreenSaver.Lock"] },
                        { icon: "ui-logout", label: "Log out", cmd: ["qdbus-qt6", "org.kde.LogoutPrompt", "/LogoutPrompt", "promptLogout"] },
                        { icon: "ui-reboot", label: "Restart", cmd: ["qdbus-qt6", "org.kde.LogoutPrompt", "/LogoutPrompt", "promptReboot"] },
                        { icon: "ui-power", label: "Shut down", cmd: ["qdbus-qt6", "org.kde.LogoutPrompt", "/LogoutPrompt", "promptShutDown"] }
                    ]
                    Item {
                        id: pw
                        required property var modelData
                        Layout.fillWidth: true
                        implicitHeight: 34
                        Rectangle { anchors.fill: parent; color: pwm.containsMouse ? Qt.rgba(0.9, 0.88, 0.84, 0.12) : Qt.rgba(0.04, 0.06, 0.09, 0.6)
                                    border.color: pwm.containsMouse ? Theme.silver : Theme.line; border.width: 1 }
                        Row {
                            anchors.centerIn: parent
                            spacing: 6
                            Image { anchors.verticalCenter: parent.verticalCenter; source: Theme.asset(pw.modelData.icon + ".svg"); sourceSize: Qt.size(18, 18) }
                            SkyText { anchors.verticalCenter: parent.verticalCenter; text: pw.modelData.label; font.pixelSize: 15 }
                        }
                        MouseArea {
                            id: pwm
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: { win.open = false; Quickshell.execDetached(pw.modelData.cmd) }
                        }
                    }
                }
            }
        }
    }
}
