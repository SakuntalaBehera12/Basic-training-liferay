#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

function main {
	rm -fr /opt/Postman

	local postman_version=10.21.0

	download https://dl.pstmn.io/download/version/${postman_version}/linux64 postman-${postman_version}-linux-x64.tar.gz

	tar fxz ${SEEDER_CACHE_DIR}/postman-${postman_version}-linux-x64.tar.gz -C /opt

	echo "[Desktop Entry]" > /usr/share/applications/postman.desktop
	echo "Exec=/opt/Postman/Postman" >> /usr/share/applications/postman.desktop
	echo "Icon=/opt/Postman/app/resources/app/assets/icon.png" >> /usr/share/applications/postman.desktop
	echo "Name=Postman" >> /usr/share/applications/postman.desktop
	echo "Terminal=false" >> /usr/share/applications/postman.desktop
	echo "Type=Application" >> /usr/share/applications/postman.desktop
}

main