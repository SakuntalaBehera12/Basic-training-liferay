#!/bin/bash

source ../_common.sh

#
# https://support.1password.com/install-linux/#centos-fedora-or-red-hat-enterprise-linux
# https://developer.1password.com/docs/cli/get-started/
#

function add_repo {
    sudo bash -c "echo \"[1password]\" > /etc/yum.repos.d/1password.repo"

    sudo bash -c "echo \"name=1Password Stable Channel\" >> /etc/yum.repos.d/1password.repo"
    sudo bash -c "echo \"baseurl=https://downloads.1password.com/linux/rpm/stable/\\\$basearch\" >> /etc/yum.repos.d/1password.repo"
    sudo bash -c "echo \"enabled=1\" >> /etc/yum.repos.d/1password.repo"
    sudo bash -c "echo \"gpgcheck=1\" >> /etc/yum.repos.d/1password.repo"
    sudo bash -c "echo \"repo_gpgcheck=1\" >> /etc/yum.repos.d/1password.repo"
    sudo bash -c "echo \"gpgkey=https://downloads.1password.com/linux/keys/1password.asc\" >> /etc/yum.repos.d/1password.repo"

    sudo rpm --import https://downloads.1password.com/linux/keys/1password.asc
}

function install_1password {
    if command -v 1password >/dev/null 2>&1
    then
        echo "1password already installed on this computer."
    else
        sudo dnf check-update -y 1password

        dnf_install 1password
    fi
}

function install_1password_cli {
    if command -v op >/dev/null 2>&1
    then
        echo "1password CLI already installed on this computer."
    else
        sudo dnf check-update -y 1password-cli

        dnf_install 1password-cli
    fi
}

function main {
    add_repo
    install_1password
    install_1password_cli
}

main