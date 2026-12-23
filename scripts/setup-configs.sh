
#!/bin/bash

set -Eeuo pipefail

# Locate project directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_DIR="$HOME/.config"
BACKUP_DIR="$HOME/.config-backup/$(date +%Y%m%d-%H%M%S)"

echo "Setting up desktop configurations..."

# Create backup directory
mkdir -p "$BACKUP_DIR"

# Configuration directories to deploy
CONFIGS=(hypr waybar kitty)

for config in "${CONFIGS[@]}"; do

    SOURCE="$SCRIPT_DIR/configs/$config"
    DEST="$CONFIG_DIR/$config"

    if [[ ! -d "$SOURCE" ]]; then
        echo "Skipping $config: source not found."
        continue
    fi

    # Backup existing configuration
    if [[ -d "$DEST" ]]; then
        echo "Backing up $config..."
        cp -a "$DEST" "$BACKUP_DIR/"
    fi

    # Deploy configuration
    mkdir -p "$DEST"
    cp -a "$SOURCE/." "$DEST/"

    echo "Installed $config."

done

# Ensure Waybar script is executable
chmod +x "$CONFIG_DIR/waybar/auto-reload.sh"


# Install custom Waybar tray icons
ICON_DIR="$HOME/.local/share/icons/hicolor/scalable/apps"
ICON_THEME_DIR="$HOME/.local/share/icons/hicolor"

mkdir -p "$ICON_DIR"

cp -f "$SCRIPT_DIR/configs/waybar/icons/wifi.svg" \
    "$ICON_DIR/wifi-custom.svg"

cp -f "$SCRIPT_DIR/configs/waybar/icons/bluetooth.svg" \
    "$ICON_DIR/bluetooth-custom.svg"

# Install hicolor theme index
cp -f /usr/share/icons/hicolor/index.theme "$ICON_THEME_DIR/"

# Refresh icon cache
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -f "$ICON_THEME_DIR"
fi

echo "Installed custom tray icons."

# Install wallpaper
WALLPAPER_DIR="$HOME/Pictures/Wallpapers"

mkdir -p "$WALLPAPER_DIR"
cp -f "$SCRIPT_DIR/assets/blue-romantic.jpg" "$WALLPAPER_DIR/"

echo "Installed wallpaper."

echo ""
echo "Configuration deployment completed."
echo "Backups: $BACKUP_DIR"
