#!/usr/bin/env python3
"""Skyrim rice sound events: a horn at login, a thud on lock, a bell on unlock."""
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
# login horn: wait until PipeWire has a default output, then give the desktop a moment
def login_when_ready(tries=[0]):
    tries[0] += 1
    ok = subprocess.run(["wpctl", "inspect", "@DEFAULT_AUDIO_SINK@"], stdout=subprocess.DEVNULL,
                        stderr=subprocess.DEVNULL).returncode == 0
    if ok:
        GLib.timeout_add_seconds(3, lambda: play("login") and False)
        return False
    return tries[0] < 30  # retry every second for up to 30 s
GLib.timeout_add_seconds(1, login_when_ready)
GLib.MainLoop().run()
