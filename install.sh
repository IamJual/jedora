#!/usr/bin/env bash
set -e

# ==========================================
# Fedora base
# ==========================================

sudo dnf install -y @base-x @core @hardware-support @networkmanager-submodules @fonts

# ==========================================
# Enable other repos
# ==========================================

# Terra
sudo dnf install --nogpgcheck --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' terra-release
sudo dnf config-manager setopt 'terra*.includepkgs=noctalia-greeter,luciole'

# Copr
sudo dnf copr enable -y lionheartp/Hyprland

# ==========================================
# Main OS packages
# ==========================================

# Main system functionality
sudo dnf install -y hyprland hyprland-uwsm uwsm xdg-desktop-portal-hyprland hyprland-guiutils hyprpicker hyprpolkitagent xorg-x11-server-Xwayland qt5-qtwayland qt6-qtwayland
sudo dnf install -y greetd noctalia noctalia-greeter luciole

# Display
sudo dnf install -y brightnessctl ddcutil

# Audio
sudo dnf install -y pipewire pipewire-pulseaudio wireplumber playerctl pavucontrol

# Screenshot and Clipboard
sudo dnf install -y wl-clipboard grim slurp

# Polkit
sudo dnf install -y polkit

# Storage
sudo dnf install -y udiskie gvfs

# Desktop Integration
sudo dnf install -y xdg-user-dirs xdg-utils xdg-terminal-exec xdg-desktop-portal-gtk

# Notifications
sudo dnf install -y libnotify

# Keyring
sudo dnf install -y gnome-keyring gnome-keyring-pam


# ==========================================
# Graphics and hardware
# ==========================================

sudo dnf install -y mesa-vulkan-drivers nvtop fwupd smartmontools thermald intel-lpmd upower

# ==========================================
# Terminal and CLI utilities
# ==========================================

sudo dnf install -y bash-completion bat btop eza fastfetch fd-find fzf git gh ripgrep rsync zoxide curl wget2-wget 7zip unzip unrar ImageMagick

# ==========================================
# Applications
# ==========================================

sudo dnf install -y kitty firefox

# ==========================================
# Noctalia Greeter Setup
# ==========================================

if ! id greeter &>/dev/null; then
    sudo useradd --system --create-home --home-dir /var/lib/greeter --shell /sbin/nologin greeter
fi

sudo systemd-tmpfiles --create noctalia-greeter.conf

sudo env GREETER_USER=greeter noctalia-greeter-apply-appearance --setup-system

sudo mkdir -p /etc/greetd
sudo tee /etc/greetd/config.toml > /dev/null <<'EOF'
[terminal]
vt = 1

[default_session]
command = "noctalia-greeter-session"
user = "greeter"
EOF

sudo systemctl enable NetworkManager
sudo systemctl enable bluetooth
sudo systemctl enable greetd

# Disable other display managers if installed
sudo systemctl disable gdm 2>/dev/null || true
sudo systemctl disable sddm 2>/dev/null || true

sudo systemctl set-default graphical.target

# ==========================================
# Copy .config
# ==========================================

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

if [ -d "$SCRIPT_DIR/.config" ]; then
    echo "Copying .config into ~/.config..."

    mkdir -p "$HOME/.config"

    cp -a "$SCRIPT_DIR/.config/." "$HOME/.config/"

    echo ".config copied successfully!"
else
    echo "WARNING: No .config folder found next to the script."
fi