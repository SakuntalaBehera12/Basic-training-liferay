#!/bin/bash

source ../_common.sh

function main {
	rm -fr /usr/local/bin/ClipGrab-*

	local clip_grab_version=3.9.7

	download https://download.clipgrab.org/ClipGrab-${clip_grab_version}-x86_64.AppImage

	cp ${SEEDER_CACHE_DIR}/ClipGrab-${clip_grab_version}-x86_64.AppImage /usr/local/bin

	chmod a+x /usr/local/bin/ClipGrab-${clip_grab_version}-x86_64.AppImage

	#dnf_install ffmpeg qtwebkit

	echo "[Desktop Entry]" > /usr/share/applications/clipgrab.desktop
	echo "Exec=/usr/local/bin/ClipGrab-${clip_grab_version}-x86_64.AppImage" >> /usr/share/applications/clipgrab.desktop
	echo "Icon=/usr/share/applications/clipgrab.svg" >> /usr/share/applications/clipgrab.desktop
	echo "Name=ClipGrab" >> /usr/share/applications/clipgrab.desktop
	echo "Terminal=false" >> /usr/share/applications/clipgrab.desktop
	echo "Type=Application" >> /usr/share/applications/clipgrab.desktop

	cp data/clipgrab.svg /usr/share/applications
}

main