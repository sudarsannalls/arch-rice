
#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Verify required configuration files
REQUIRED_FILES=(
    "$SCRIPT_DIR/system/greetd/config.toml"
    "$SCRIPT_DIR/system/NetworkManager/conf.d/wifi-powersave.conf"
    "$SCRIPT_DIR/system/firewalld/services/localsend.xml"
)

for file in "${REQUIRED_FILES[@]}"; do
    if [[ ! -f "$file" ]]; then
        echo "ERROR: Missing configuration file: $file"
        exit 1
    fi
done

echo "Deploying system configurations..."

# Function to deploy configuration files
deploy_config() {
    local source="$1"
    local destination="$2"

    if [[ ! -f "$source" ]]; then
        echo "ERROR: Missing source: $source"
        exit 1
    fi

    if sudo test -f "$destination"; then
        local backup="${destination}.backup-$(date +%Y%m%d-%H%M%S)"
        sudo cp -a "$destination" "$backup"
        echo "Backup created: $backup"
    fi

    sudo install -D -m 644 "$source" "$destination"
    echo "Installed: $destination"
}

# Greetd configuration
deploy_config \
    "$SCRIPT_DIR/system/greetd/config.toml" \
    "/etc/greetd/config.toml"

# NetworkManager Wi-Fi configuration
deploy_config \
    "$SCRIPT_DIR/system/NetworkManager/conf.d/wifi-powersave.conf" \
    "/etc/NetworkManager/conf.d/wifi-powersave.conf"

# LocalSend service definition for Firewalld
deploy_config \
    "$SCRIPT_DIR/system/firewalld/services/localsend.xml" \
    "/etc/firewalld/services/localsend.xml"

# Reload NetworkManager configuration if running
if systemctl is-active --quiet NetworkManager; then
    echo "Reloading NetworkManager..."
    sudo nmcli general reload
else
    echo "NetworkManager is not running. Configuration will apply when started."
fi

echo "System configurations deployed successfully."
