# Arch Rice

A personal Arch Linux desktop setup and automated installation project built around **Hyprland**.

Arch Rice automates package installation, desktop configuration deployment, system configuration and service setup to make reproducing the desktop environment on another Arch Linux machine easier.

## Features

- **Window Manager:** Hyprland
- **Status Bar:** Waybar
- **Terminal:** Kitty
- **Application Launcher:** Wofi
- **File Manager:** Nemo
- **Lock Screen:** Hyprlock
- **Wallpaper Manager:** Hyprpaper
- **Login Manager:** greetd with tuigreet
- **Notifications:** Mako
- **Audio:** PipeWire and WirePlumber
- **Network:** NetworkManager
- **Bluetooth:** BlueZ and Blueman
- **Power Management:** power-profiles-daemon

### Additional utilities

- Chromium and Google Chrome
- MPV media player
- Image viewer (imv)
- Hyprshot screenshot utility
- GPU Screen Recorder with its graphical interface for desktop recording
- Brightness and volume controls
- Playerctl media controls
- Notepad Next
- Free Download Manager
- Custom Waybar tray icons
- Custom wallpaper

## Project Structure

```text
arch-rice/
├── assets/
│   └── blue-romantic.jpg
├── configs/
│   ├── gtk/
│   ├── hypr/
│   ├── kitty/
│   ├── waybar/
│   └── wofi/
├── packages/
│   ├── aur.txt
│   ├── nvidia.txt
│   ├── official-all.txt
│   ├── official.txt
├── scripts/
│   ├── setup-packages.sh
│   ├── setup-configs.sh
│   ├── setup-services.sh
│   └── setup-system.sh
├── system/
│   ├── greetd/
│   ├── NetworkManager/
│   └── firewalld/
│       └── services/
│           └── localsend.xml
└── install.sh
```

## Requirements

- A working Arch Linux installation.
- A normal user account with sudo privileges.
- Internet connection.
- An x86_64 system.
- A supported Linux kernel and matching headers for the optional NVIDIA DKMS installation.

The installer uses `pacman`, Git and `makepkg`. It installs `yay` automatically if it is not already available.

## Installation

### 1. Download the project

Clone the repository:

```bash
git clone https://github.com/sudarsannalls/arch-rice.git
```

Alternatively, download the repository as a ZIP from GitHub and extract it.

### 2. Enter the project directory

```bash
cd arch-rice
```

### 3. Make scripts executable

```bash
chmod +x install.sh scripts/*.sh
```

### 4. Run the installer

```bash
./install.sh
```

**Do not run the installer with sudo.** It requests elevated privileges internally when required.

## Installation Process

The installer runs four stages:

| Stage | Description |
|---|---|
| Package Installation | Installs official and AUR packages. |
| User Configurations | Backs up and deploys desktop configurations, icons and wallpaper. |
| System Configurations | Backs up and deploys greetd and NetworkManager settings. |
| System Services | Enables required system services and configures Firewalld. |

### NVIDIA Drivers

The installer detects NVIDIA hardware and offers an optional driver installation.

The configured NVIDIA packages use DKMS:

- `nvidia-580xx-dkms`
- `nvidia-580xx-utils`

Matching kernel headers are installed for supported standard Arch kernels when the NVIDIA option is selected.

You can skip NVIDIA installation during setup.

## Backup and Recovery

Existing user configurations are backed up under:

```text
~/.config-backup/
```

System configuration backups are created alongside the original files with a timestamped `.backup` suffix.

For example:

```text
/etc/greetd/config.toml.backup-YYYYMMDD-HHMMSS
```

These backups allow you to restore your previous configurations if required.

## After Installation

Once all four stages complete successfully, reboot:

```bash
sudo reboot
```

The system should start with greetd and allow you to log into the Hyprland session.

## Customisation

You can customise the setup before installation:

- Edit Hyprland settings in `configs/hypr/`.
- Modify Waybar layout and appearance in `configs/waybar/`.
- Change Kitty settings in `configs/kitty/`.
- Replace the wallpaper in `assets/`.
- Add or remove official packages in `packages/official.txt`.
- GPU Screen Recorder (`gpu-screen-recorder`) and its graphical interface (`gpu-screen-recorder-ui`) are included in the official package list.
- LocalSend (`localsend`) and Firewalld (`firewalld`) are included in the official package list.
- Firewalld is enabled with the `public` zone as the default zone. The project adds a dedicated `localsend` service allowing TCP and UDP port `53317`.
- If UFW is active, the installer disables its service before enabling Firewalld. It does not automatically uninstall the UFW package; remove it manually with `sudo pacman -Rns ufw` if it is still installed.
- Add or remove AUR packages in `packages/aur.txt`.
- Modify optional NVIDIA packages in `packages/nvidia.txt`.

## Important Notes

- The official package installation stage runs `pacman -Syu`, which performs a full system upgrade.
- Existing configurations are backed up before deployment.
- The installer overwrites the selected configuration directories with project configurations.
- NVIDIA installation is optional.
- Review package lists and configuration files before running the installer.
- This project is primarily developed and tested on the author's Arch Linux environment. Hardware and configuration compatibility may vary on other machines.

## Disclaimer

This project is provided as a personal desktop configuration and automation project. Use it at your own discretion. Always maintain backups of important data and configurations before making system-level changes.

## License

Choose a licence before distributing or accepting contributions. If you intend to publish this project publicly, consider adding an MIT licence.
