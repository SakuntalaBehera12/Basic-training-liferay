#!/bin/bash

source ../_common.sh

#
# https://support.1password.com/install-linux/#centos-fedora-or-red-hat-enterprise-linux
# https://developer.1password.com/docs/cli/get-started/
#

main() {

    add_repo
    1password
    1password_cli
}

add_repo() {
# add 1password repo to yum repos
sudo bash -c "echo \"[1password]\" > /etc/yum.repos.d/1password.repo"

sudo bash -c "echo \"name=1Password Stable Channel\" >> /etc/yum.repos.d/1password.repo"
sudo bash -c "echo \"baseurl=https://downloads.1password.com/linux/rpm/stable/\\\$basearch\" >> /etc/yum.repos.d/1password.repo"
sudo bash -c "echo \"enabled=1\" >> /etc/yum.repos.d/1password.repo"
sudo bash -c "echo \"gpgcheck=1\" >> /etc/yum.repos.d/1password.repo"
sudo bash -c "echo \"repo_gpgcheck=1\" >> /etc/yum.repos.d/1password.repo"
sudo bash -c "echo \"gpgkey=https://downloads.1password.com/linux/keys/1password.asc\" >> /etc/yum.repos.d/1password.repo"

sudo rpm --import https://downloads.1password.com/linux/keys/1password.asc
}

1password() {
# install 1password
    if command -v 1password >/dev/null 2>&1
    then
            echo "1password already installed on this computer."
    else
            sudo dnf check-update -y 1password && sudo dnf install 1password -y
    fi
}

1password_cli() {
# install 1password CLI
    if command -v op >/dev/null 2>&1
    then
            echo "1password CLI already installed on this computer."
    else
            sudo dnf check-update -y 1password-cli && sudo dnf install 1password-cli -y
    fi
}

main