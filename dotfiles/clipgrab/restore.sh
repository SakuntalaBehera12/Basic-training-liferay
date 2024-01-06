#!/bin/bash

source ../_common.sh

function main {
	rm -fr /usr/local/bin/ClipGrab-*

	local clip_grab_version=3.9.7

	download https://download.clipgrab.org/ClipGrab-${clip_grab_version}-x86_64.AppImage

	cp ${SEEDER_CACHE_DIR}/ClipGrab-${clip_grab_version}-x86_64.AppImage /usr/local/bin

	chmod a+x /usr/local/bin/ClipGrab-${clip_grab_version}-x86_64.AppImage

	#dnf_install ffmpeg qtwebkit

	#
	# https://discussion.fedoraproject.org/t/f38-i-can-not-install-ffmpeg-so-can-i-rotate-videos-with-some-other-library/81477
	#

	dnf_install ffmpeg-free

	#
	# https://stackoverflow.com/questions/66253521/clipgrab-error-downloading-youtube-dl-ssl-handshake-failed
	#

	local yq_version=2023.12.30

	download https://github.com/yt-dlp/yt-dlp/releases/download/${yq_version}/yt-dlp yt-dlp-${yq_version}

	run_as_me mkdir -p /home/me/.liferay-device/me/.local/share/ClipGrab/ClipGrab

	run_as_me cp ${SEEDER_CACHE_DIR}/yt-dlp-${yq_version} /home/me/.liferay-device/me/.local/share/ClipGrab/ClipGrab/yt-dlp

	echo "[Desktop Entry]" > /usr/share/applications/clipgrab.desktop
	echo "Exec=env HOME=/home/me/.liferay-device/me /usr/local/bin/ClipGrab-${clip_grab_version}-x86_64.AppImage" >> /usr/share/applications/clipgrab.desktop
	echo "Icon=/usr/share/applications/clipgrab.svg" >> /usr/share/applications/clipgrab.desktop
	echo "Name=ClipGrab" >> /usr/share/applications/clipgrab.desktop
	echo "Terminal=false" >> /usr/share/applications/clipgrab.desktop
	echo "Type=Application" >> /usr/share/applications/clipgrab.desktop

	cp data/clipgrab.svg /usr/share/applications
}

main