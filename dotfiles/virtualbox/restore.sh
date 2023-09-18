#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

dnf -qy remove VirtualBox-*

dnf -qy install "kernel-devel-uname-r == $(uname -r)"

dnf_install VirtualBox akmod-VirtualBox

usermod --append --groups vboxusers me

restore_from_original /usr/share/applications/virtualbox.desktop

sed -i "s@Exec=VirtualBox %U@Exec=env HOME=/home/me/.liferay-device/me VirtualBox %U@" /usr/share/applications/virtualbox.desktop