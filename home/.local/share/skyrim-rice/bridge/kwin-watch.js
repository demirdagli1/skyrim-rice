// Pushes window and desktop state to org.skyrim.Bridge whenever it changes.
function info(w) {
    const g = w.frameGeometry;
    return {
        id: w.internalId.toString(),
        app: w.resourceClass,
        desktopFile: w.desktopFileName,
        title: w.caption,
        active: w === workspace.activeWindow,
        minimized: w.minimized,
        fullScreen: w.fullScreen,
        onAll: w.onAllDesktops,
        desktops: w.desktops.map(d => d.id),
        x: g.x, y: g.y, w: g.width, h: g.height
    };
}
function relevant(w) { return w.normalWindow && !w.skipTaskbar; }
function send() {
    const ds = workspace.desktops;
    callDBus("org.skyrim.Bridge", "/Bridge", "org.skyrim.Bridge", "Update", JSON.stringify({
        windows: workspace.windowList().filter(relevant).map(info),
        desktops: ds.map(d => ({ id: d.id, name: d.name })),
        current: ds.indexOf(workspace.currentDesktop)
    }));
}
function hook(w) {
    if (!relevant(w)) return;
    w.captionChanged.connect(send);
    w.minimizedChanged.connect(send);
    w.fullScreenChanged.connect(send);
    w.desktopsChanged.connect(send);
    w.maximizedChanged.connect(send);
    w.interactiveMoveResizeFinished.connect(send);
    // skip the flood during a drag; the finished signal above covers its end
    w.frameGeometryChanged.connect(() => { if (!w.move && !w.resize) send(); });
}
workspace.windowList().forEach(hook);
workspace.windowAdded.connect(w => { hook(w); send(); });
workspace.windowRemoved.connect(send);
workspace.windowActivated.connect(send);
workspace.currentDesktopChanged.connect(send);
workspace.desktopsChanged.connect(send);
send();
