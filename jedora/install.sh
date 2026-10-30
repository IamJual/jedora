#!/bin/bash

if [[ -f "./scripts/install.sh" ]]; then
    chmod +x ./scripts/install.sh
    sudo bash ./scripts/install.sh
else
    echo "Error: ./scripts/install.sh not found!"
    exit 1
fi