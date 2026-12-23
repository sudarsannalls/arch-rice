
#!/bin/bash

set -euo pipefail

echo "Configuring system services..."

# Disable UFW if it is still active before enabling Firewalld.
if systemctl is-active --quiet ufw; then
    echo "Disabling UFW..."
    sudo systemctl disable --now ufw
fi

# Enable essential services
SERVICES=(
    NetworkManager
    bluetooth
    power-profiles-daemon
    firewalld
)

for service in "${SERVICES[@]}"; do
    echo "Enabling $service..."
    sudo systemctl enable --now "$service"
done

# Add LocalSend's TCP/UDP port to the default public zone.
echo "Configuring the LocalSend Firewalld service..."
sudo firewall-cmd --permanent --zone=public --add-service=localsend
sudo firewall-cmd --reload

# Enable greetd for the next boot.
# Do not start it immediately, as this can terminate the current session.
echo "Enabling greetd..."
sudo systemctl enable greetd

echo "System services configured."
