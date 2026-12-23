
#!/bin/bash

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$SCRIPT_DIR"

echo "================================"
echo "   ARCH RICE - PACKAGE SETUP"
echo "================================"

# Check sudo access
if ! sudo -v; then
    echo "Sudo authentication failed."
    exit 1
fi

# Install official packages
echo "[1/4] Installing official packages..."

mapfile -t OFFICIAL_PACKAGES < <(
    grep -vE '^[[:space:]]*(#|$)' packages/official.txt
)

if ((${#OFFICIAL_PACKAGES[@]})); then
    sudo pacman -Syu --needed "${OFFICIAL_PACKAGES[@]}"
else
    echo "No official packages listed."
fi

# Install yay if missing
if ! command -v yay >/dev/null 2>&1; then

    echo "[2/4] Installing AUR helper..."

    sudo pacman -S --needed git base-devel

    BUILD_DIR="$(mktemp -d)"
    trap 'rm -rf "$BUILD_DIR"' EXIT

    git clone https://aur.archlinux.org/yay.git "$BUILD_DIR/yay"

    (
        cd "$BUILD_DIR/yay"
        makepkg -si
    )

    rm -rf "$BUILD_DIR"
    trap - EXIT

else
    echo "[2/4] yay already installed."
fi

# Install regular AUR packages
echo "[3/4] Installing AUR packages..."

mapfile -t AUR_PACKAGES < <(
    grep -vE '^[[:space:]]*(#|$)' packages/aur.txt
)

if ((${#AUR_PACKAGES[@]})); then
    yay -S --needed "${AUR_PACKAGES[@]}"
else
    echo "No AUR packages listed."
fi

# Optional NVIDIA driver installation
echo "[4/4] Checking NVIDIA hardware..."

if ! command -v lspci >/dev/null 2>&1; then
    echo "lspci unavailable. Skipping NVIDIA detection."

elif lspci -nn | grep -qi 'NVIDIA'; then

    echo "NVIDIA hardware detected."

    mapfile -t NVIDIA_PACKAGES < <(
        grep -vE '^[[:space:]]*(#|$)' packages/nvidia.txt
    )

    if ((${#NVIDIA_PACKAGES[@]} == 0)); then
        echo "No NVIDIA packages configured."
    else
        read -rp "Install NVIDIA drivers? [y/N]: " answer

        if [[ "$answer" =~ ^[Yy]$ ]]; then

            # Detect supported installed kernels
            HEADER_PACKAGES=()

            for kernel in linux linux-lts linux-zen linux-hardened; do
                if pacman -Q "$kernel" >/dev/null 2>&1; then
                    HEADER_PACKAGES+=("${kernel}-headers")
                fi
            done

            if ((${#HEADER_PACKAGES[@]} == 0)); then
                echo "No supported kernel package detected."
                echo "Skipping NVIDIA installation."
            else
                # Install DKMS and matching kernel headers
                sudo pacman -S --needed dkms "${HEADER_PACKAGES[@]}"

                # Install NVIDIA drivers
                yay -S --needed "${NVIDIA_PACKAGES[@]}"

                echo "NVIDIA driver installation completed."
            fi
        else
            echo "NVIDIA installation skipped."
        fi
    fi

else
    echo "No NVIDIA hardware detected. Skipping."
fi

echo "================================"
echo " Package installation completed."
echo "================================"
