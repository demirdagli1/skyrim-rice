#!/usr/bin/env bash
# Installs the Skyrim boot splash. To undo: sudo plymouth-set-default-theme -R bgrt
set -e
sudo cp -r "$(dirname "$0")/skyrim" /usr/share/plymouth/themes/
sudo plymouth-set-default-theme -R skyrim
echo "Done. It will show on the next boot."
