#!/usr/bin/env bash
# Copies the current files from the running system into the repo. Run after a change, then git commit.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
rm -rf home && mkdir -p home
grep -v '^#' files.txt | while read -r p; do
    [ -z "$p" ] && continue
    if [ -e "$HOME/$p" ]; then
        mkdir -p "home/$(dirname "$p")"
        cp -a "$HOME/$p" "home/$p"
    else
        echo "missing, skipped: $p" >&2
    fi
done
# large copies: the SDDM wallpaper and fonts are added at install time
rm -f home/.local/share/skyrim-rice/sddm/skyrim/assets/wallpaper.png home/.local/share/skyrim-rice/sddm/skyrim/assets/*.ttf
# the home folder path becomes a placeholder
grep -rlZ "$HOME" home 2>/dev/null | xargs -0 -r sed -i "s|$HOME|@HOME@|g" || true
# Firefox
prof=$(find "$HOME/.config/mozilla/firefox" "$HOME/.mozilla/firefox" -maxdepth 1 -name "*.default-release" 2>/dev/null | head -1 || true)
if [ -n "$prof" ]; then
    mkdir -p firefox && cp "$prof/user.js" firefox/ && cp -r "$prof/chrome" firefox/
fi
echo "Collected."
