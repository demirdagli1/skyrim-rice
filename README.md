# Skyrim rice

A Skyrim-themed desktop for Fedora 44 + KDE Plasma 6 (Wayland).

KWin stays as the window manager. Plasma only runs for the wallpaper. The bars, dock, launcher, widgets and notifications are written with [Quickshell](https://quickshell.org).

## What's inside

- **Quickshell shell:** `~/.config/quickshell/skyrim`. Bars, dock, launcher, quick access, orbit view, music card, system monitor, popups, dragon notifications, live wallpaper and on-screen displays.
- **Lock and logout screens:** `~/.local/share/plasma/shells/org.skyrim.desktop`. A shell package that only replaces these two screens. A systemd drop-in keeps the desktop itself on `org.kde.plasma.desktop`.
- **Login screen:** SDDM theme `sddm/skyrim`.
- **Boot splash:** Plymouth theme `plymouth/skyrim`.
- **Other themes:**
  - Window borders (Aurorae).
  - Alt+Tab switcher.
  - Kvantum app style.
  - Colour scheme.
  - Konsole profile, prompt and greeting.
  - Firefox look.
- **Sounds:** synthesized for this rice (`sounds/`). Notification, burn, login, lock.
- **Bridge scripts:** for the KWin window list, stay-awake and sound events (`bridge/`).

Global shortcuts (`kglobalshortcutsrc`) are never touched. The Meta key opens our launcher through an invisible widget that takes over Plasma's "application launcher" shortcut.

## Install

```bash
git clone <this repo> ~/skyrim-rice && cd ~/skyrim-rice
./install.sh packages   # quickshell (COPR), cava, kvantum, python modules... (sudo)
./install.sh            # files, icon/cursor/font downloads, settings, starts the shell
./install.sh desktop    # removes Plasma panels, sets up the desktop (wipes your layout, asks first)
./install.sh sddm       # login screen (sudo)
./install.sh plymouth   # boot splash (sudo)
```

Then log out and back in.

Every file that gets overwritten is first backed up to `~/rice-backups/install-<date>/`.

## Updating

If you changed something on the running system, collect it back into the repo:

```bash
./collect.sh && git add -A && git commit -m "update" && git push
```

## Notes

- The live wallpaper video is not in the repo. Put your own as VP9 at `~/.local/share/skyrim-rice/live/whiterun.webm`:
  `ffmpeg -i video.mp4 -an -c:v libvpx-vp9 -b:v 0 -crf 28 -row-mt 1 whiterun.webm`.
  Fedora's Intel driver can't decode H.264 in hardware, but it can decode VP9.
  The "Live wallpaper" button in the power popup turns it on and off.
- Weather location: create `~/.config/skyrim-rice/location.json` with `{ "city": "Oslo", "lat": 59.91, "lon": 10.75 }`. Oslo is used until it exists.
- To go back to Plasma Login Manager: `sudo systemctl enable --force plasmalogin.service`
- To go back to the default boot splash: `sudo plymouth-set-default-theme -R bgrt`
- Fonts: Cinzel and Cormorant Garamond (SIL Open Font License).
- The Skyrim name and emblem belong to Bethesda. This is a personal fan rice.
