
#!/usr/bin/env bash
# Fedora 45 Minimal -> Hyprland + Noctalia + Luciole
# AMD Desktop PC
# Safe to run again. Preserves existing Hyprland config.

set -Eeuo pipefail

trap 'echo "Installation failed on line $LINENO." >&2' ERR

# ------------------------------------------------------------
# Helpers
# ------------------------------------------------------------

if [[ $EUID -eq 0 ]]; then
    SUDO=""
else
    SUDO="sudo"
fi

install_packages() {
    $SUDO dnf install -y "$@"
}

# Identify the normal desktop user.
TARGET_USER="${SUDO_USER:-${TARGET_USER:-}}"

if [[ -z "$TARGET_USER" ]]; then
    if [[ $EUID -ne 0 ]]; then
        TARGET_USER="$(id -un)"
    else
        echo "ERROR: Run with sudo from your normal user account."
        echo "Example: sudo ./install.sh"
        exit 1
    fi
fi

if ! id "$TARGET_USER" >/dev/null 2>&1; then
    echo "ERROR: User $TARGET_USER does not exist."
    exit 1
fi

TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
TARGET_GROUP="$(id -gn "$TARGET_USER")"

if [[ -z "$TARGET_HOME" || "$TARGET_USER" == "root" ]]; then
    echo "ERROR: Invalid desktop user."
    exit 1
fi

FEDORA_VERSION="$(rpm -E %fedora)"

if [[ "$FEDORA_VERSION" != "45" ]]; then
    echo "ERROR: This script targets Fedora 45."
    echo "Detected Fedora $FEDORA_VERSION."
    exit 1
fi

echo
echo "=========================================="
echo " Fedora 45 - Hyprland + Noctalia"
echo " AMD Desktop Installation"
echo "=========================================="
echo
echo "Desktop user: $TARGET_USER"
echo "Home: $TARGET_HOME"
echo

# ------------------------------------------------------------
# 1. Fedora basics
# ------------------------------------------------------------

echo "[1/11] Installing Fedora basics..."

install_packages \
    dnf5-plugins \
    flatpak \
    git \
    curl \
    wget2-wget \
    jq \
    fastfetch \
    bash-completion \
    unzip \
    7zip \
    pciutils \
    NetworkManager \
    NetworkManager-wifi

# ------------------------------------------------------------
# 2. Repositories
# ------------------------------------------------------------

echo "[2/11] Configuring repositories..."

# Hyprland COPR
if ! dnf copr list --enabled 2>/dev/null | grep -q 'lionheartp/Hyprland'; then
    $SUDO dnf copr enable -y lionheartp/Hyprland
fi

# RPM Fusion Free
if ! rpm -q rpmfusion-free-release >/dev/null 2>&1; then
    $SUDO dnf install -y \
        "https://download1.rpmfusion.org/free/fedora/rpmfusion-free-release-${FEDORA_VERSION}.noarch.rpm"
fi

# RPM Fusion Nonfree
if ! rpm -q rpmfusion-nonfree-release >/dev/null 2>&1; then
    $SUDO dnf install -y \
        "https://download1.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${FEDORA_VERSION}.noarch.rpm"
fi

# Terra repository
if ! rpm -q terra-release >/dev/null 2>&1; then
    $SUDO dnf install -y \
        --nogpgcheck \
        --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' \
        terra-release
fi

# Only the packages we need from Terra.
$SUDO dnf config-manager setopt \
    "terra.includepkgs=noctalia-greeter*,luciole*"

# Refresh repository metadata.
$SUDO dnf makecache --refresh

# ------------------------------------------------------------
# 3. AMD graphics
# ------------------------------------------------------------

echo "[3/11] Installing AMD graphics support..."

install_packages \
    amd-gpu-firmware \
    mesa-dri-drivers \
    mesa-vulkan-drivers \
    mesa-va-drivers-freeworld \
    libva-utils \
    vulkan-tools

# ------------------------------------------------------------
# 4. Hyprland
# ------------------------------------------------------------

echo "[4/11] Installing Hyprland..."

install_packages \
    hyprland \
    hyprland-uwsm \
    uwsm \
    hyprland-guiutils \
    hyprpicker \
    xdg-desktop-portal-hyprland \
    xorg-x11-server-Xwayland

# ------------------------------------------------------------
# 5. Noctalia and login components
# ------------------------------------------------------------

echo "[5/11] Installing Noctalia..."

install_packages \
    noctalia \
    noctalia-greeter \
    greetd \
    dbus-daemon

# ------------------------------------------------------------
# 6. Desktop infrastructure
# ------------------------------------------------------------

echo "[6/11] Installing desktop infrastructure..."

install_packages \
    xdg-desktop-portal \
    xdg-desktop-portal-gtk \
    xdg-user-dirs \
    xdg-utils \
    xdg-terminal-exec \
    qt6-qtwayland \
    plasma-integration \
    adw-gtk3-theme \
    papirus-icon-theme \
    dconf \
    gnome-keyring \
    gnome-keyring-pam \
    gcr \
    polkit \
    libnotify \
    wl-clipboard \
    grim \
    slurp \
    playerctl \
    brightnessctl \
    udiskie \
    upower \
    tuned-ppd

# ------------------------------------------------------------
# 7. Audio, networking and hardware
# ------------------------------------------------------------

echo "[7/11] Installing hardware support..."

install_packages \
    pipewire \
    pipewire-pulseaudio \
    wireplumber \
    bluez \
    NetworkManager-wifi \
    nm-connection-editor \
    gvfs \
    gvfs-fuse \
    gvfs-smb \
    udisks2 \
    fuse-libs \
    bolt

# ------------------------------------------------------------
# 8. Fonts, applications and system functionality
# ------------------------------------------------------------

echo "[8/11] Installing fonts, applications and system tools..."

# Original applications and fonts are preserved.

install_packages \
    google-noto-sans-fonts \
    google-noto-sans-cjk-fonts \
    google-noto-color-emoji-fonts \
    jetbrains-mono-fonts-all \
    rsms-inter-fonts \
    redhat-display-fonts \
    redhat-text-fonts \
    liberation-fonts-all \
    kitty \
    luciole \
    ffmpegthumbnailer \
    ark \
    firefox \
    pavucontrol \
    ffmpeg

# Basic operating system maintenance and security.
install_packages \
    firewalld \
    fwupd \
    chrony \
    smartmontools \
    nvme-cli \
    lm_sensors \
    usbutils \
    lshw

# ------------------------------------------------------------
# 9. Configure Hyprland startup
# ------------------------------------------------------------

echo "[9/11] Configuring Hyprland startup..."

HYPR_DIR="$TARGET_HOME/.config/hypr"
HYPR_CONFIG="$HYPR_DIR/hyprland.conf"

# Create configuration directory.
$SUDO install -d \
    -o "$TARGET_USER" \
    -g "$TARGET_GROUP" \
    "$HYPR_DIR"

# Create a minimal working configuration if none exists.
if [[ ! -f "$HYPR_CONFIG" ]]; then

    echo "Creating starter Hyprland configuration..."

    $SUDO tee "$HYPR_CONFIG" >/dev/null <<'EOF'
# ------------------------------------------------------------
# Hyprland - Starter configuration
# Customize this file whenever you are ready.
# ------------------------------------------------------------

$mainMod = SUPER
$terminal = kitty

# Start Noctalia Shell automatically.
exec-once = noctalia --daemon

# Basic terminal shortcut.
bind = $mainMod, RETURN, exec, $terminal

# Close active window.
bind = $mainMod, Q, killactive

# Exit Hyprland.
bind = $mainMod, M, exit

EOF

else

    # Preserve existing configuration.
    # Only add Noctalia startup if it is missing.

    if ! grep -q 'exec-once.*noctalia' "$HYPR_CONFIG"; then

        echo "Adding Noctalia startup to existing Hyprland configuration..."

        $SUDO tee -a "$HYPR_CONFIG" >/dev/null <<'EOF'

# Start Noctalia Shell.
exec-once = noctalia --daemon

EOF
    fi

fi

# Ensure the normal user owns their configuration.
$SUDO chown -R "$TARGET_USER:$TARGET_GROUP" "$HYPR_DIR"

# ------------------------------------------------------------
# 10. Configure Noctalia Greeter
# ------------------------------------------------------------

echo "[10/11] Configuring Noctalia Greeter..."

GREETER_SESSION="$(command -v noctalia-greeter-session || true)"

if [[ -z "$GREETER_SESSION" ]]; then
    echo "ERROR: noctalia-greeter-session was not found."
    exit 1
fi

# Create greeter account if the package did not create it.
if ! getent passwd greeter >/dev/null; then
    $SUDO useradd \
        --system \
        --user-group \
        --home-dir /var/lib/greeter \
        --create-home \
        --shell /sbin/nologin \
        greeter
fi

# Allow greeter access to graphics and input devices.
for group in video input; do
    if getent group "$group" >/dev/null; then
        $SUDO usermod -aG "$group" greeter
    fi
done

# Prepare persistent greeter state directory.
$SUDO tee /etc/tmpfiles.d/noctalia-greeter.conf >/dev/null <<'EOF'
d /var/lib/noctalia-greeter 0750 greeter greeter -
EOF

$SUDO systemd-tmpfiles --create \
    /etc/tmpfiles.d/noctalia-greeter.conf

# Configure greetd.
$SUDO mkdir -p /etc/greetd

if [[ -f /etc/greetd/config.toml ]]; then
    if ! grep -q 'noctalia-greeter-session' /etc/greetd/config.toml; then
        $SUDO cp -n /etc/greetd/config.toml \
            /etc/greetd/config.toml.backup || true
    fi
fi

$SUDO tee /etc/greetd/config.toml >/dev/null <<EOF
[default_session]
command = "$GREETER_SESSION"
user = "greeter"
EOF

# Initialize greeter state and configuration.
GREETER_APPLY="$(command -v noctalia-greeter-apply-appearance || true)"

if [[ -z "$GREETER_APPLY" ]]; then
    echo "ERROR: Noctalia Greeter setup utility was not found."
    exit 1
fi

$SUDO env GREETER_USER=greeter \
    "$GREETER_APPLY" --setup-system

# ------------------------------------------------------------
# 11. Enable services and graphical boot
# ------------------------------------------------------------

echo "[11/11] Enabling services..."

$SUDO systemctl enable NetworkManager.service
$SUDO systemctl enable bluetooth.service
$SUDO systemctl enable tuned.service

# Essential system services.
$SUDO systemctl enable firewalld.service
$SUDO systemctl enable chronyd.service
$SUDO systemctl enable fstrim.timer

# Firmware update checks, when available.
if systemctl list-unit-files --no-legend |
    grep -q '^fwupd-refresh.timer'; then
    $SUDO systemctl enable fwupd-refresh.timer
fi

# Disable any existing display manager.
if systemctl is-enabled display-manager.service >/dev/null 2>&1; then
    $SUDO systemctl disable display-manager.service
fi

# Enable Noctalia Greeter.
$SUDO systemctl enable greetd.service

# Boot into graphical mode.
$SUDO systemctl set-default graphical.target

# Create standard user directories.
$SUDO -u "$TARGET_USER" \
    xdg-user-dirs-update || true

# ------------------------------------------------------------
# Finished
# ------------------------------------------------------------

echo
echo "=========================================="
echo " Installation completed!"
echo "=========================================="
echo ""
echo "Reboot with:"
echo "  sudo reboot"
echo
