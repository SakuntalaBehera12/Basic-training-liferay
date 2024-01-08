#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

#
# https://help.liferay.com/hc/en-us/articles/360050600212
#

rm -fr /opt/liferay-developer-studio

download https://releases-cdn.liferay.com/tools/ide/3.9.7/LiferayWorkspacewithDevStudio-202207131011-linux-x64-installer.run

chmod a+x ${SEEDER_CACHE_DIR}/LiferayWorkspacewithDevStudio-202207131011-linux-x64-installer.run

export JAVA_HOME="/opt/java/jdk8"

export PATH="${JAVA_HOME}/bin:${PATH}"

${SEEDER_CACHE_DIR}/LiferayWorkspacewithDevStudio-202207131011-linux-x64-installer.run \
	--clitools 0 \
	--installDir /opt \
	--java_executable /opt/java/jdk8/bin/java \
	--mode unattended \
	--productkey dxp

echo "[Desktop Entry]" > /usr/share/applications/liferaydeveloperstudio.desktop
echo "Exec=/opt/liferay-developer-studio/DeveloperStudio" >> /usr/share/applications/liferaydeveloperstudio.desktop
echo "Icon=/opt/liferay-developer-studio/icon.xpm" >> /usr/share/applications/liferaydeveloperstudio.desktop
echo "Name=Liferay Developer Studio" >> /usr/share/applications/liferaydeveloperstudio.desktop
echo "Terminal=false" >> /usr/share/applications/liferaydeveloperstudio.desktop
echo "Type=Application" >> /usr/share/applications/liferaydeveloperstudio.desktop