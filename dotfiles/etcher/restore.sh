#!/bin/bash

source ../_common.sh

function main {
	rm -fr /usr/local/bin/balenaEtcher-*

	local etcher_version=1.18.12

	download https://github.com/balena-io/etcher/releases/download/v${etcher_version}/balenaEtcher-${etcher_version}-x64.AppImage

	cp ${SEEDER_CACHE_DIR}/balenaEtcher-${etcher_version}-x64.AppImage -d /usr/local/bin

	chmod a+x /usr/local/bin/balenaEtcher-${etcher_version}-x64.AppImage

	echo "[Desktop Entry]" > /usr/share/applications/etcher.desktop
	echo "Exec=/usr/local/bin/balenaEtcher-${etcher_version}-x64.AppImage" >> /usr/share/applications/etcher.desktop
	echo "Icon=/usr/share/applications/etcher.svg" >> /usr/share/applications/etcher.desktop
	echo "Name=Etcher" >> /usr/share/applications/etcher.desktop
	echo "Terminal=false" >> /usr/share/applications/etcher.desktop
	echo "Type=Application" >> /usr/share/applications/etcher.desktop

	cp data/etcher.svg /usr/share/applications

	echo "me ALL= /usr/local/bin/balenaEtcher-${etcher_version}-x64.AppImage" > /etc/sudoers.d/balena_etcher
}

main