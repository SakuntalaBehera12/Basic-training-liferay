#!/bin/bash

source ../_common.sh

function main {
	rm -fr /usr/local/bin/balenaEtcher-*

	local etcher_version=1.7.9

	download https://github.com/balena-io/etcher/releases/download/v${etcher_version}/balena-etcher-electron-${etcher_version}-linux-x64.zip

	unzip data/balena-etcher-electron-${etcher_version}-linux-x64.zip -d /usr/local/bin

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