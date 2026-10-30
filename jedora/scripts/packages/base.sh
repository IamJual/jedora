#!/bin/bash

base_packages=(
    "@core" "Smallest possible installation" "ON"

    "@fonts" "Fonts packages for rendering text on the desktop." "ON"

    "@hardware-support" "Hardware-specific utilities." "ON"

    "@multimedia" "Audio/video framework common to desktops" "ON"

    "@networkmanager-submodules" "NetworkManager submodules" "ON"

    "@printing" "Printing utilities" "ON"

    "@standard" "Common system utilities" "ON"

    "@base-graphical" "Common packages for graphical sessions" "ON"

    "@guest-desktop-agents" "Agents for virtualized desktops" "OFF"

    "@dial-up" "Dial-up networking packages" "OFF"

    "@input-methods" "International text input packages" "ON"

    "@admin-tools" "Graphical administration tools" "ON"
)