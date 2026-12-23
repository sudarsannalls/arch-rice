
#!/bin/bash

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "========================================"
echo "          ARCH RICE INSTALLER"
echo "========================================"

# Verify operating system
if [[ ! -f /etc/arch-release ]]; then
    echo "ERROR: This installer requires Arch Linux."
    exit 1
fi

# Verify execution as normal user
if [[ "$EUID" -eq 0 ]]; then
    echo "ERROR: Do not run this installer as root."
    exit 1
fi

# Verify required scripts
SCRIPTS=(
    scripts/setup-packages.sh
    scripts/setup-configs.sh
    scripts/setup-services.sh
    scripts/setup-system.sh
)

for script in "${SCRIPTS[@]}"; do
    if [[ ! -x "$script" ]]; then
        echo "ERROR: Missing or non-executable script: $script"
        exit 1
    fi
done

# Verify required package lists
PACKAGE_FILES=(
    packages/official.txt
    packages/aur.txt
    packages/nvidia.txt
)

for file in "${PACKAGE_FILES[@]}"; do
    if [[ ! -f "$file" ]]; then
        echo "ERROR: Missing package list: $file"
        exit 1
    fi
done

# Verify required assets
ASSETS=(
    assets/blue-romantic.jpg
)

for asset in "${ASSETS[@]}"; do
    if [[ ! -f "$asset" ]]; then
        echo "ERROR: Missing asset: $asset"
        exit 1
    fi
done

# Verify required configuration directories
CONFIG_DIRS=(
    configs/hypr
    configs/waybar
    configs/kitty
    configs/waybar/icons
)

for dir in "${CONFIG_DIRS[@]}"; do
    if [[ ! -d "$dir" ]]; then
        echo "ERROR: Missing configuration directory: $dir"
        exit 1
    fi
done

# Verify custom tray icons
ICONS=(
    configs/waybar/icons/wifi.svg
    configs/waybar/icons/bluetooth.svg
)

for icon in "${ICONS[@]}"; do
    if [[ ! -f "$icon" ]]; then
        echo "ERROR: Missing icon: $icon"
        exit 1
    fi
done

# Confirm installation
echo ""
echo "This will configure your Arch Linux desktop."
echo "Existing configurations will be backed up."
echo ""

read -rp "Continue? [y/N]: " answer

if [[ ! "$answer" =~ ^[Yy]$ ]]; then
    echo "Installation cancelled."
    exit 0
fi

# Request sudo authentication
sudo -v

# Installation stages
run_stage() {
    local name="$1"
    local script="$2"

    echo ""
    echo "========================================"
    echo " $name"
    echo "========================================"

    bash "$script"

    echo "$name completed."
}

run_stage "PACKAGE INSTALLATION" "scripts/setup-packages.sh"
run_stage "USER CONFIGURATIONS" "scripts/setup-configs.sh"
run_stage "SYSTEM CONFIGURATIONS" "scripts/setup-system.sh"
run_stage "SYSTEM SERVICES" "scripts/setup-services.sh"

echo ""
echo "========================================"
echo "       INSTALLATION COMPLETED"
echo "========================================"
echo "Please reboot your system."
