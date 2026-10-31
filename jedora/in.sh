
#!/usr/bin/env bash

set -e

echo "=== Jual's Fedora + Nix + Hyprland install script ==="

# -----------------------------------------
# Fedora: Operating system and integration
# -----------------------------------------

echo
echo "=== Updating Fedora ==="
sudo dnf upgrade --refresh -y

echo
echo "=== Installing Fedora foundation ==="
sudo dnf install -y \
    @base-x \
    @core \
    @fonts \
    @hardware-support \
    @multimedia \
    @networkmanager-submodules \
    @printing \
    NetworkManager \
    pipewire \
    wireplumber \
    xorg-x11-server-Xwayland \
    xdg-desktop-portal \
    sddm \
    polkit \
    nix \
    nix-daemon \
    curl \
    git

echo
echo "=== Enabling system services ==="
sudo systemctl enable --now NetworkManager
sudo systemctl enable --now nix-daemon

# -----------------------------------------
# Nix: Personal environment
# -----------------------------------------

echo
echo "=== Configuring Nix features ==="

export NIX_CONFIG="experimental-features = nix-command flakes"

echo
echo "=== Installing Hyprland and desktop packages through Nix ==="

nix profile install \
    nixpkgs#hyprland \
    nixpkgs#waybar \
    nixpkgs#quickshell \
    nixpkgs#kitty \
    nixpkgs#rofi-wayland \
    nixpkgs#hyprpaper \
    nixpkgs#hyprlock \
    nixpkgs#hypridle \
    nixpkgs#hyprpolkitagent \
    nixpkgs#xdg-desktop-portal-hyprland \
    nixpkgs#thunar \
    nixpkgs#btop \
    nixpkgs#fastfetch \
    nixpkgs#swaylock \
    nixpkgs#swayidle \
    nixpkgs#playerctl \
    nixpkgs#brightnessctl \
    nixpkgs#wl-clipboard

echo
echo "=== Installing nixGL for Fedora graphics integration ==="

nix profile install github:nix-community/nixGL --impure

# -----------------------------------------
# SDDM: Hyprland login session
# -----------------------------------------

echo
echo "=== Creating Hyprland session launcher ==="

sudo tee /usr/local/bin/hyprland-nix-session > /dev/null <<'EOF'
#!/usr/bin/env bash

export PATH="$HOME/.nix-profile/bin:$PATH"
export XDG_DATA_DIRS="$HOME/.nix-profile/share:/usr/local/share:/usr/share"

exec "$HOME/.nix-profile/bin/nixGL" \
     "$HOME/.nix-profile/bin/Hyprland"
EOF

sudo chmod +x /usr/local/bin/hyprland-nix-session

echo
echo "=== Registering Hyprland with SDDM ==="

sudo mkdir -p /usr/share/wayland-sessions

sudo tee /usr/share/wayland-sessions/hyprland-nix.desktop > /dev/null <<'EOF'
[Desktop Entry]
Name=Hyprland (Nix)
Comment=Hyprland Wayland Session
Exec=/usr/local/bin/hyprland-nix-session
Type=Application
DesktopNames=Hyprland
EOF

# -----------------------------------------
# Boot configuration
# -----------------------------------------

echo
echo "=== Configuring graphical boot ==="

sudo systemctl enable sddm
sudo systemctl set-default graphical.target

# -----------------------------------------
# Finished
# -----------------------------------------

echo
echo "=========================================="
echo "       FEDORA + NIX SETUP COMPLETE"
echo "=========================================="
echo
echo "Fedora: Operating system and hardware"
echo "Nix:    Hyprland and desktop applications"
echo
echo "Installed desktop:"
echo "- Hyprland"
echo "- Quickshell"
echo "- Waybar"
echo "- Kitty"
echo "- Rofi"
echo "- Hyprpaper"
echo "- Hyprlock"
echo "- Hypridle"
echo "- Hyprpolkitagent"
echo "- Thunar"
echo
echo "Reboot your computer."
echo "Select 'Hyprland (Nix)' in SDDM."
echo
echo "=========================================="
