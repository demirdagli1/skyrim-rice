#!/usr/bin/env bash
# Skyrim rice installer (Fedora + KDE Plasma 6, Wayland).
#
#   ./install.sh            files + settings (no sudo, global shortcuts are left alone)
#   ./install.sh packages   installs the needed packages (sudo)
#   ./install.sh desktop    removes Plasma panels and sets up the desktop (wipes your current layout!)
#   ./install.sh sddm       switches the login screen to SDDM with the Skyrim theme (sudo)
#   ./install.sh plymouth   installs the boot splash (sudo)
#   ./install.sh all        all of the above, in order
#
# Every existing file is backed up to ~/rice-backups/install-<date>/ before it is overwritten.
set -euo pipefail
REPO="$(dirname "$(readlink -f "$0")")"
STAMP=$(date +%Y%m%d-%H%M%S)
BACKUP="$HOME/rice-backups/install-$STAMP"
say() { printf '\e[38;2;185;199;214m◆ %s\e[0m\n' "$*"; }

# ---------------------------------------------------------------- packages
install_packages() {
    say "Installing packages"
    sudo dnf copr enable -y errornointernet/quickshell
    sudo dnf install -y quickshell cava kvantum python3-gobject python3-dbus python3-pillow \
        qt6-qtmultimedia kdialog curl git unzip fastfetch
}

# ---------------------------------------------------------------- files
install_files() {
    say "Copying files (backup: $BACKUP)"
    mkdir -p "$BACKUP"
    grep -v '^#' "$REPO/files.txt" | while read -r p; do
        [ -z "$p" ] && continue
        [ -e "$REPO/home/$p" ] || continue
        if [ -e "$HOME/$p" ]; then
            mkdir -p "$BACKUP/$(dirname "$p")"
            cp -a "$HOME/$p" "$BACKUP/$p"
            rm -rf "${HOME:?}/$p"
        fi
        mkdir -p "$HOME/$(dirname "$p")"
        cp -a "$REPO/home/$p" "$HOME/$p"
        # turn the placeholder into this machine's home folder
        grep -rlZ '@HOME@' "$HOME/$p" 2>/dev/null | xargs -0 -r sed -i "s|@HOME@|$HOME|g" || true
    done
    # wallpaper and fonts for the SDDM theme
    cp "$HOME/.local/share/skyrim-rice/wallpaper-4k.png" "$HOME/.local/share/skyrim-rice/sddm/skyrim/assets/wallpaper.png"
    cp "$HOME"/.local/share/fonts/skyrim/*.ttf "$HOME/.local/share/skyrim-rice/sddm/skyrim/assets/"
    mkdir -p "$HOME/.config/skyrim-rice" "$HOME/.local/share/skyrim-rice/live"
    [ -f "$HOME/.config/skyrim-rice/live-wallpaper.txt" ] || echo "" > "$HOME/.config/skyrim-rice/live-wallpaper.txt"
    # bash prompt
    grep -q 'skyrim-rice/prompt.bash' "$HOME/.bashrc" 2>/dev/null ||
        echo '[ -f ~/.config/skyrim-rice/prompt.bash ] && . ~/.config/skyrim-rice/prompt.bash' >> "$HOME/.bashrc"
    # Firefox
    prof=$(find "$HOME/.config/mozilla/firefox" "$HOME/.mozilla/firefox" -maxdepth 1 -name "*.default-release" 2>/dev/null | head -1 || true)
    if [ -n "$prof" ]; then
        [ -e "$prof/chrome" ] && cp -a "$prof/chrome" "$BACKUP/firefox-chrome"
        cp "$REPO/firefox/user.js" "$prof/"; mkdir -p "$prof/chrome"; cp "$REPO"/firefox/chrome/* "$prof/chrome/"
    else
        say "No Firefox profile found, skipped"
    fi
    fc-cache -f >/dev/null
}

# ---------------------------------------------------------------- downloads (icons, cursor, terminal font)
download_themes() {
    local tmp; tmp=$(mktemp -d)
    if [ ! -d "$HOME/.local/share/icons/Bibata-Modern-Ice" ]; then
        say "Downloading cursor"
        curl -sL -o "$tmp/b.tar.xz" https://github.com/ful1e5/Bibata_Cursor/releases/latest/download/Bibata-Modern-Ice.tar.xz
        tar xf "$tmp/b.tar.xz" -C "$HOME/.local/share/icons/"
    fi
    mkdir -p "$HOME/.icons"; ln -sfn "$HOME/.local/share/icons/Bibata-Modern-Ice" "$HOME/.icons/Bibata-Modern-Ice"
    if [ ! -d "$HOME/.local/share/icons/Colloid-Grey-Nord-Dark" ]; then
        say "Downloading icon theme"
        git clone -q --depth 1 https://github.com/vinceliuice/Colloid-icon-theme.git "$tmp/colloid"
        (cd "$tmp/colloid" && bash ./install.sh -s nord -t grey >/dev/null)
    fi
    if [ ! -d "$HOME/.local/share/fonts/JetBrainsMonoNerd" ]; then
        say "Downloading terminal font"
        curl -sL -o "$tmp/jb.zip" https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip
        mkdir -p "$HOME/.local/share/fonts/JetBrainsMonoNerd"; unzip -oq "$tmp/jb.zip" -d "$HOME/.local/share/fonts/JetBrainsMonoNerd"
        fc-cache -f >/dev/null
    fi
    rm -rf "$tmp"
}

# ---------------------------------------------------------------- settings
apply_settings() {
    say "Applying settings"
    for f in kwinrc kdeglobals plasmarc plasmashellrc kscreenlockerrc konsolerc kcminputrc; do
        [ -f "$HOME/.config/$f" ] && cp "$HOME/.config/$f" "$BACKUP/$f"
    done
    local k=kwriteconfig6
    # window borders, Alt+Tab, hot corners off
    $k --file kwinrc --group org.kde.kdecoration2 --key library org.kde.kwin.aurorae
    $k --file kwinrc --group org.kde.kdecoration2 --key theme __aurorae__svg__SkyrimNord
    $k --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnLeft ""
    $k --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnRight IAX
    $k --file kwinrc --group TabBox --key LayoutName skyrim
    $k --file kwinrc --group Effect-overview --key BorderActivate 9
    $k --file kwinrc --group Effect-windowview --key BorderActivateAll 9
    $k --file kwinrc --group ElectricBorders --key TopLeft None
    # colours, app style, title font, icons, cursor
    plasma-apply-colorscheme SkyrimNord >/dev/null || true
    $k --file kdeglobals --group KDE --key widgetStyle kvantum
    $k --file kdeglobals --group WM --key activeFont "Cinzel,10,-1,5,600,0,0,0,0,0,0,0,0,0,0,1"
    mkdir -p "$HOME/.config/Kvantum"; printf '[General]\ntheme=SkyrimNord\n' > "$HOME/.config/Kvantum/kvantum.kvconfig"
    /usr/libexec/plasma-changeicons Colloid-Grey-Nord-Dark >/dev/null 2>&1 || true
    plasma-apply-cursortheme Bibata-Modern-Ice >/dev/null 2>&1 || true
    # Plasma theme; Plasma's own OSD is off (the shell draws its own)
    $k --file plasmarc --group Theme --key name default
    $k --file plasmarc --group OSD --key Enabled false
    # lock and logout screens come from our shell package; the desktop shell is pinned by systemd
    $k --file plasmashellrc --group Shell --key ShellPackage org.skyrim.desktop
    $k --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key Image "$HOME/.local/share/skyrim-rice/wallpaper-4k.png"
    $k --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key PreviewImage "$HOME/.local/share/skyrim-rice/wallpaper-4k.png"
    # Konsole
    $k --file konsolerc --group "Desktop Entry" --key DefaultProfile Skyrim.profile
    $k --file konsolerc --group KonsoleWindow --key ShowMenuBarByDefault false
    $k --file konsolerc --group MainWindow --group "Toolbar mainToolBar" --key Hidden true
    $k --file konsolerc --group MainWindow --group "Toolbar sessionToolbar" --key Hidden true
    $k --file konsolerc --group TabBar --key TabBarVisibility ShowTabBarWhenNeeded
    systemctl --user daemon-reload
    qdbus-qt6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
    # mako must not grab the notification name while the shell restarts
    systemctl --user mask mako.service >/dev/null 2>&1 || true
    # reload D-Bus config so our notification server can take the name
    dbus-send --session --dest=org.freedesktop.DBus --type=method_call /org/freedesktop/DBus org.freedesktop.DBus.ReloadConfig || true
}

# ---------------------------------------------------------------- desktop layout (destructive)
setup_desktop() {
    say "Setting up the Plasma desktop: panels will be removed, desktop icons hidden"
    read -r -p "Your current panel layout will be deleted. Continue? [y/N] " ans
    [ "$ans" = "y" ] || { say "Skipped"; return; }
    local rc="$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc"
    [ -f "$rc" ] && cp "$rc" "$BACKUP/appletsrc"
    qdbus-qt6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "
        panels().forEach(p => p.remove());
        desktops().forEach(d => {
            d.wallpaperPlugin = 'org.kde.image';
            d.currentConfigGroup = ['Wallpaper', 'org.kde.image', 'General'];
            d.writeConfig('Image', 'file://$HOME/.local/share/skyrim-rice/wallpaper-4k.png');
        });
        const w = desktops()[0].addWidget('org.skyrim.launcherproxy', 0, 0, 1, 1);
        w.globalShortcut = 'Alt+F1';
    "
    # plain desktop instead of the folder view
    systemctl --user stop plasma-plasmashell.service
    sed -i 's/^plugin=org.kde.plasma.folder$/plugin=org.kde.desktopcontainment/' "$rc"
    systemctl --user start plasma-plasmashell.service
}

# ---------------------------------------------------------------- start the shell
start_shell() {
    say "Starting the shell"
    # runs as a user service: restarts by itself if it crashes or grows past 3 GB
    rm -f "$HOME/.config/autostart/skyrim-shell.desktop"
    qs kill -c skyrim >/dev/null 2>&1 || true
    systemctl --user daemon-reload
    systemctl --user enable --now skyrim-shell.service
    setsid python3 "$HOME/.local/share/skyrim-rice/bridge/sound-events.py" >/dev/null 2>&1 < /dev/null &
}

install_sddm() {
    say "Installing SDDM and the login theme"
    sudo dnf install -y sddm sddm-wayland-plasma
    sudo rm -rf /usr/share/sddm/themes/skyrim
    sudo cp -r "$HOME/.local/share/skyrim-rice/sddm/skyrim" /usr/share/sddm/themes/skyrim
    sudo chmod -R a+rX /usr/share/sddm/themes/skyrim
    sudo mkdir -p /etc/sddm.conf.d
    printf '[Theme]\nCurrent=skyrim\n' | sudo tee /etc/sddm.conf.d/10-skyrim.conf >/dev/null
    sudo systemctl enable --force sddm.service
    say "To go back: sudo systemctl enable --force plasmalogin.service"
}

install_plymouth() {
    say "Installing the boot splash (may take a few minutes)"
    sudo cp -r "$HOME/.local/share/skyrim-rice/plymouth/skyrim" /usr/share/plymouth/themes/
    sudo plymouth-set-default-theme -R skyrim
    say "To undo: sudo plymouth-set-default-theme -R bgrt"
}

case "${1:-}" in
    "")        install_files; download_themes; apply_settings; start_shell ;;
    packages)  install_packages ;;
    desktop)   setup_desktop ;;
    sddm)      install_sddm ;;
    plymouth)  install_plymouth ;;
    all)       install_packages; install_files; download_themes; apply_settings; setup_desktop; start_shell; install_sddm; install_plymouth ;;
    *)         sed -n '2,12p' "$0" ;;
esac
say "Done. Some things (title font, cursor, app style) settle fully after you log out and back in."
