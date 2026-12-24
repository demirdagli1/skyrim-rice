pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Left quick-access entries, stored in ~/.config/skyrim-rice/quicknav.json.
// Edit the file by hand or with the editor (right-click the column).
Singleton {
    id: root
    readonly property string home: Quickshell.env("HOME")
    property var entries: []

    function expand(t) { return t.startsWith("~") ? home + t.slice(1) : t }
    function save(list) {
        root.entries = list;
        file.setText(JSON.stringify(list, null, 2) + "\n");
    }
    function open(e) {
        // "app:<desktop id>" starts an installed application; anything else goes to xdg-open
        if (e.target.startsWith("app:")) {
            const app = DesktopEntries.byId(e.target.slice(4)) ?? DesktopEntries.heuristicLookup(e.target.slice(4));
            if (app) app.execute(); else console.warn("quick access: no app", e.target);
            return;
        }
        Quickshell.execDetached(["xdg-open", expand(e.target)])
    }

    FileView {
        id: file
        path: root.home + "/.config/skyrim-rice/quicknav.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try { root.entries = JSON.parse(text()) } catch (e) { console.warn("quicknav.json is not valid JSON:", e) }
        }
    }
}
