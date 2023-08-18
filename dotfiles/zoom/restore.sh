#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

rpm --import https://zoom.us/linux/download/pubkey

dnf_install libxkbcommon-x11 xcb-util-image xcb-util-keysyms

rpm_install zoom https://zoom.us/client/5.15.7.6521/zoom_x86_64.rpm zoom-5.15.7.6521.x86_64.rpm

restore_from_original /usr/share/applications/Zoom.desktop

sed -i "s@Exec=/usr/bin/zoom %U@Exec=env HOME=/home/me/.liferay-device/me /usr/bin/zoom %U@" /usr/share/applications/Zoom.desktop