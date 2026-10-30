#!/bin/bash

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

source "$SCRIPT_DIR/functions.sh"

source "$SCRIPT_DIR/packages/base.sh"
source "$SCRIPT_DIR/packages/extra.sh"
source "$SCRIPT_DIR/packages/hyprland.sh"

mkdir -p "$SCRIPT_DIR/../logs"

LOG="$SCRIPT_DIR/../logs/install-script-$(date +%d-%H%M%S).log"
exec > >(tee -a "$LOG") 2>&1

setup_ui
show_welcome

if ! confirm_installation; then
    echo "Exiting..."
    exit 1
fi

base_command=$(select_packages base_packages) || exit 1
hyprland_command=$(select_packages hyprland_packages) || exit 1
extra_command=$(select_packages extra_packages) || exit 1

# Print commands
print_commands "$base_command" "$hyprland_command" "$extra_command"