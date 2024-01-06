#!/bin/bash

source ../_common.sh

rm -fr /opt/eclipse
rm -fr ~/.eclipse

download https://download.eclipse.org/technology/epp/downloads/release/2023-12/R/eclipse-jee-2023-12-R-linux-gtk-x86_64.tar.gz

tar fxz ${SEEDER_CACHE_DIR}/eclipse-jee-2023-12-R-linux-gtk-x86_64.tar.gz -C /opt

download https://github.com/srasul/Eclipse-Bulk-Import/raw/master/BulkImportPlugin_1.0.0.jar

cp ${SEEDER_CACHE_DIR}/BulkImportPlugin_1.0.0.jar /opt/eclipse/plugins

echo "[Desktop Entry]" > /usr/share/applications/eclipse.desktop
echo "Exec=/opt/eclipse/eclipse" >> /usr/share/applications/eclipse.desktop
echo "Icon=/opt/eclipse/icon.xpm" >> /usr/share/applications/eclipse.desktop
echo "Name=Eclipse" >> /usr/share/applications/eclipse.desktop
echo "Terminal=false" >> /usr/share/applications/eclipse.desktop
echo "Type=Application" >> /usr/share/applications/eclipse.desktop