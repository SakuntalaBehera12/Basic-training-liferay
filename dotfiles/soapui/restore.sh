#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

function main {
	local soapui_version=5.7.2

	rm -fr /opt/SoapUI-${soapui_version}

	download https://dl.eviware.com/soapuios/${soapui_version}/SoapUI-${soapui_version}-linux-bin.tar.gz

	tar fxz ${SEEDER_CACHE_DIR}/SoapUI-${soapui_version}-linux-bin.tar.gz -C /opt

	cp data/sp_icon-clr.svg /opt/SoapUI-${soapui_version}

	restore_from_original /opt/SoapUI-${soapui_version}/bin/soapui.sh

	sed -i "s@java $JAVA_OPTS@/opt/java/jdk11/bin/java $JAVA_OPTS@" /opt/SoapUI-${soapui_version}/bin/soapui.sh

	echo "[Desktop Entry]" > /usr/share/applications/soapui.desktop
	echo "Exec=/opt/SoapUI-${soapui_version}/bin/soapui.sh" >> /usr/share/applications/soapui.desktop
	echo "Icon=/opt/SoapUI-${soapui_version}/sp_icon-clr.svg" >> /usr/share/applications/soapui.desktop
	echo "Name=SoapUI" >> /usr/share/applications/soapui.desktop
	echo "Terminal=false" >> /usr/share/applications/soapui.desktop
	echo "Type=Application" >> /usr/share/applications/soapui.desktop
}

main