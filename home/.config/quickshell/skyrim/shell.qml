//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    Variants {
        model: Quickshell.screens
        Scope {
            required property var modelData
            LazyLoader { active: Theme.preview; PreviewBackdrop { screen: modelData } }
            LiveWallpaper { screen: modelData }
            Ornaments   { screen: modelData }
            Orbit       { id: orbit; screen: modelData }
            Crest       { screen: modelData; orbit: orbit }
            NavEditor   { id: navEditor; screen: modelData }
            QuickNav    { screen: modelData; navEditor: navEditor }
            RightColumn { screen: modelData }
            MediaWidget { screen: modelData }
            BarLeft     { screen: modelData }
            Dock        { screen: modelData }
            Popups      { id: popups; screen: modelData }
            BarRight    { id: rightBar; screen: modelData; popups: popups }
            CornerDesktop { screen: modelData; rightBar: rightBar }
            OsdWindow   { screen: modelData }
            Launcher    { id: launcher; screen: modelData }
            Notifications { screen: modelData }
            // qs ipc call skyrim popup ses|ag|pil|takvim  ·  launcher  ·  navEditor
            IpcHandler {
                target: "skyrim"
                function popup(m: string): void { popups.toggle(m) }
                function launcher(): void { Bridge.launcherToggled() }
                function navEditor(): void { navEditor.open = !navEditor.open }
                function category(name: string): void { launcher.toggleGroup(name) }
                function orbit(): void { orbit.open = !orbit.open }
                function showDesktop(): void { Bridge.toggleDesktop() }
                function liveWallpaper(): void { Toggles.cycleLive() }
            }
        }
    }
}
