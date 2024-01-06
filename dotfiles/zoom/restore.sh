#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

function main {
	rpm --import https://zoom.us/linux/download/pubkey

	dnf_install libxkbcommon-x11 xcb-util-image xcb-util-keysyms

	local zoom_version=5.17.1.1840

	rpm_install zoom https://zoom.us/client/${zoom_version}/zoom_x86_64.rpm zoom-${zoom_version}.x86_64.rpm

	restore_from_original /usr/share/applications/Zoom.desktop

	sed -i "s@Exec=/usr/bin/zoom %U@Exec=env HOME=/home/me/.liferay-device/me /usr/bin/zoom %U@" /usr/share/applications/Zoom.desktop
}

main