#!/usr/bin/env python3
"""Bridge between KWin and the Skyrim Quickshell.

KWin does not give Quickshell a window list, so a KWin script pushes window
state here over DBus and this process prints it to stdout as JSON lines.
Commands from Quickshell arrive on stdin and run as one-shot KWin scripts.
It also serves org.skyrim.Bridge.ToggleLauncher so the Meta key can open
the Quickshell launcher.
"""
import json, os, sys, tempfile, itertools
import dbus, dbus.service
from dbus.mainloop.glib import DBusGMainLoop
from gi.repository import GLib

NAME = "org.skyrim.Bridge"
WATCH_PLUGIN = "skyrim-bridge-watch"
HERE = os.path.dirname(os.path.abspath(__file__))
RUN_DIR = tempfile.mkdtemp(prefix="skyrim-bridge-")
counter = itertools.count()


def emit(obj):
    sys.stdout.write(json.dumps(obj) + "\n")
    sys.stdout.flush()


def scripting():
    return dbus.Interface(dbus.SessionBus().get_object("org.kde.KWin", "/Scripting"),
                          "org.kde.kwin.Scripting")


def run_oneshot(js):
    """Run a short KWin script once, then unload it."""
    name = "skyrim-bridge-cmd-%d" % next(counter)
    path = os.path.join(RUN_DIR, name + ".js")
    with open(path, "w") as f:
        f.write(js)
    s = scripting()
    s.loadScript(path, name, signature="ss")
    s.start()
    GLib.timeout_add(1500, lambda: (s.unloadScript(name), os.remove(path), False)[-1])


def find(wid):
    return "const w = workspace.windowList().find(x => x.internalId.toString() === %s);\n" % json.dumps(wid)


COMMANDS = {
    "activate": lambda a: run_oneshot(find(a) + "if (w) { w.minimized = false; workspace.activeWindow = w; }"),
    "toggle":   lambda a: run_oneshot(find(a) + "if (w) { if (workspace.activeWindow === w && !w.minimized) w.minimized = true;"
                                                " else { w.minimized = false; workspace.activeWindow = w; } }"),
    "close":    lambda a: run_oneshot(find(a) + "if (w) w.closeWindow();"),
    "desktop":  lambda a: run_oneshot("const d = workspace.desktops[%d]; if (d) workspace.currentDesktop = d;" % int(a)),
    # show desktop without KWin's own effect: minimize a list of windows, or bring them back
    "minimize": lambda a: run_oneshot("const ids = %s;\n" % json.dumps(a.split(",")) +
                                      "for (const w of workspace.windowList()) if (ids.includes(w.internalId.toString())) w.minimized = true;"),
    "restore":  lambda a: run_oneshot("const ids = %s;\n" % json.dumps(a.split(",")) +
                                      "let last = null;\n"
                                      "for (const id of ids) { const w = workspace.windowList().find(x => x.internalId.toString() === id);"
                                      " if (w) { w.minimized = false; last = w; } }\n"
                                      "if (last) workspace.activeWindow = last;"),
    "refresh":  lambda a: run_oneshot("callDBus('org.skyrim.Bridge','/Bridge','org.skyrim.Bridge','Refresh');"),
}


class Bridge(dbus.service.Object):
    @dbus.service.method(NAME, in_signature="s")
    def Update(self, payload):
        try:
            emit({"type": "state", **json.loads(payload)})
        except ValueError:
            pass

    @dbus.service.method(NAME)
    def ToggleLauncher(self):
        emit({"type": "launcher"})

    @dbus.service.method(NAME)
    def Refresh(self):
        pass


def on_stdin(source, _cond):
    line = source.readline()
    if not line:
        loop.quit()
        return False
    parts = line.strip().split(" ", 1)
    cmd = COMMANDS.get(parts[0])
    if cmd:
        try:
            cmd(parts[1] if len(parts) > 1 else "")
        except Exception as e:  # never die on a bad command
            sys.stderr.write("command failed: %s\n" % e)
    return True


DBusGMainLoop(set_as_default=True)
bus = dbus.SessionBus()
bus_name = dbus.service.BusName(NAME, bus, replace_existing=True, allow_replacement=True, do_not_queue=True)
Bridge(bus, "/Bridge")

s = scripting()
if s.isScriptLoaded(WATCH_PLUGIN):
    s.unloadScript(WATCH_PLUGIN)
s.loadScript(os.path.join(HERE, "kwin-watch.js"), WATCH_PLUGIN, signature="ss")
s.start()

loop = GLib.MainLoop()
GLib.io_add_watch(sys.stdin, GLib.IO_IN | GLib.IO_HUP, on_stdin)
try:
    loop.run()
finally:
    try:
        scripting().unloadScript(WATCH_PLUGIN)
    except Exception:
        pass
