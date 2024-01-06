#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

function main {
	rm -fr /opt/netbeans

	local netbeans_version=20

	download https://dlcdn.apache.org/netbeans/netbeans/${netbeans_version}/netbeans-${netbeans_version}-bin.zip

	unzip -q ${SEEDER_CACHE_DIR}/netbeans-${netbeans_version}-bin.zip -d /opt

	echo "[Desktop Entry]" > /usr/share/applications/netbeans.desktop
	echo "Exec=/opt/netbeans/bin/netbeans --jdkhome /opt/java/jdk11 %f" >> /usr/share/applications/netbeans.desktop
	echo "Icon=/opt/netbeans/nb/netbeans.png" >> /usr/share/applications/netbeans.desktop
	echo "Name=NetBeans" >> /usr/share/applications/netbeans.desktop
	echo "Terminal=false" >> /usr/share/applications/netbeans.desktop
	echo "Type=Application" >> /usr/share/applications/netbeans.desktop
}

main