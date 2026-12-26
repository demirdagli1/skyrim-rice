#!/usr/bin/env python3
"""Skyrim rice sound events: a thud on lock, a bell on unlock (login horn turned off)."""
import os, subprocess
from gi.repository import Gio, GLib

SND = os.path.expanduser("~/.local/share/skyrim-rice/sounds/")
def play(name):
    subprocess.Popen(["pw-play", "--volume", "0.6", SND + name + ".wav"],
                     stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

def on_signal(conn, sender, path, iface, signal, params):
    play("lock" if params.unpack()[0] else "notify")

bus = Gio.bus_get_sync(Gio.BusType.SESSION)
bus.signal_subscribe(None, "org.freedesktop.ScreenSaver", "ActiveChanged", "/ScreenSaver",
                     None, Gio.DBusSignalFlags.NONE, on_signal)
GLib.MainLoop().run()
