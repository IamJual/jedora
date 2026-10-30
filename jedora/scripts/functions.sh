#!/bin/bash

setup_ui() {

    if ! command -v whiptail &>/dev/null; then
        sudo dnf install -y newt
    fi

    clear

    export NEWT_COLORS='
        root=white,black
        border=white,black
        window=white,black
        shadow=black,black
        title=yellow,black
        button=black,lightgray
        actbutton=black,cyan
        compactbutton=white,black
        textbox=white,black
        acttextbox=white,black
        entry=white,black
        label=white,black
        listbox=white,black
        actlistbox=black,cyan
        checkbox=white,black
        actcheckbox=black,cyan
    '
}

show_welcome() {
    whiptail --title "Welcome!" --msgbox "Welcome to the Jedora install script. Make sure you know what you are doing before continuing." 9 80
}

confirm_installation() {
    whiptail --title "Proceed with Installation?" --yesno "Would you like to proceed?" 7 50
}

select_packages() {
    local package_list="$1"
    local -n packages="$package_list"

    local checklist=()
    local selected

    for ((i = 0; i < ${#packages[@]}; i += 3)); do
        checklist+=(
            "${packages[i]}"
            "${packages[i+1]}"
            "${packages[i+2]}"
        )
    done

    selected=$(whiptail --title "Select Packages" --checklist "Choose what you want to install:" 25 100 15 "${checklist[@]}" 3>&1 1>&2 2>&3) || return 1

    local install_command="sudo dnf install -y"

    for package_id in $selected; do
        package_id="${package_id//\"/}"
        install_command+=" $package_id"
    done

    printf '%s\n' "$install_command"
}

print_commands() {
    echo ""
    echo "Commands to be executed:"
    echo "------------------------"
    echo "$1"
    echo "$2"
    echo "$3"
}