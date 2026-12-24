#!/usr/bin/env bash
# Skyrim login screen: installs SDDM, copies the theme, makes SDDM the login manager.
# To undo: sudo systemctl enable --force plasmalogin.service  (then reboot)
set -e
here="$(dirname "$(readlink -f "$0")")"
case "${1:-}" in
  package)  # step 1: package only (login manager unchanged)
    sudo dnf install -y sddm sddm-wayland-plasma ;;
  theme)    # step 2: theme + config (login manager still unchanged)
    sudo rm -rf /usr/share/sddm/themes/skyrim
    sudo cp -r "$here/skyrim" /usr/share/sddm/themes/skyrim
    sudo mkdir -p /etc/sddm.conf.d
    printf '[Theme]\nCurrent=skyrim\n' | sudo tee /etc/sddm.conf.d/10-skyrim.conf >/dev/null
    echo "Theme installed." ;;
  switch)   # step 3: make SDDM the login manager (from the next boot)
    sudo systemctl enable --force sddm.service
    echo "Done. SDDM will show after a reboot. To go back: sudo systemctl enable --force plasmalogin.service" ;;
  *) echo "usage: $0 package | theme | switch" ;;
esac
