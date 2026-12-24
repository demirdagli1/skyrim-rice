#!/usr/bin/env python3
"""Hold an inhibition while this process lives; killing it releases it.

  stay-awake.py awake   block sleep and the screen locker
  stay-awake.py night   turn KWin night light off (inhibit it)
The inhibitions are tied to this DBus connection."""
import signal, sys
from gi.repository import Gio, GLib

bus = Gio.bus_get_sync(Gio.BusType.SESSION)
mode = sys.argv[1] if len(sys.argv) > 1 else "awake"
why = "Stay awake"
if mode == "night":
    calls = [("org.kde.KWin", "/org/kde/KWin/NightLight", "org.kde.KWin.NightLight", "inhibit", None)]
else:
    calls = [("org.freedesktop.PowerManagement", "/org/freedesktop/PowerManagement/Inhibit",
              "org.freedesktop.PowerManagement.Inhibit", "Inhibit", GLib.Variant("(ss)", ("skyrim-shell", why))),
             ("org.freedesktop.ScreenSaver", "/ScreenSaver", "org.freedesktop.ScreenSaver", "Inhibit",
              GLib.Variant("(ss)", ("skyrim-shell", why)))]
for name, path, iface, method, args in calls:
    bus.call_sync(name, path, iface, method, args, GLib.VariantType("(u)"), Gio.DBusCallFlags.NONE, -1, None)
loop = GLib.MainLoop()
signal.signal(signal.SIGTERM, lambda *a: loop.quit())
signal.signal(signal.SIGINT, lambda *a: loop.quit())
GLib.timeout_add(500, lambda: True)  # let Python see signals
loop.run()
