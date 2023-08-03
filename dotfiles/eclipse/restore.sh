#!/bin/bash

source ../_common.sh

rm -fr /opt/eclipse
rm -fr ~/.eclipse

download https://download.eclipse.org/technology/epp/downloads/release/2023-06/R/eclipse-jee-2023-06-R-linux-gtk-x86_64.tar.gz

sudo tar fxz data/eclipse-jee-2023-06-R-linux-gtk-x86_64.tar.gz -C /opt

#sudo cp data/org.eclipse.ui.ide_3.12.2.v20161115-1450.jar /opt/eclipse/plugins

download https://github.com/srasul/Eclipse-Bulk-Import/raw/master/BulkImportPlugin_1.0.0.jar

sudo mv data/BulkImportPlugin_1.0.0.jar /opt/eclipse/plugins

echo "[Desktop Entry]" > /usr/share/applications/eclipse.desktop
echo "Exec=/opt/eclipse/eclipse" >> /usr/share/applications/eclipse.desktop
echo "Icon=/opt/eclipse/icon.xpm" >> /usr/share/applications/eclipse.desktop
echo "Name=Eclipse" >> /usr/share/applications/eclipse.desktop
echo "Terminal=false" >> /usr/share/applications/eclipse.desktop
echo "Type=Application" >> /usr/share/applications/eclipse.desktop