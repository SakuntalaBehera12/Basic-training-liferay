#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

cat <<EOF > /etc/yum.repos.d/vscode.repo
[code]
baseurl=https://packages.microsoft.com/yumrepos/vscode
enabled=1
gpgcheck=1
gpgkey=https://packages.microsoft.com/keys/microsoft.asc
name=Visual Studio Code
EOF

rpm --import https://packages.microsoft.com/keys/microsoft.asc

dnf_install code