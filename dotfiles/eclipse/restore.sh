#!/bin/bash

source ../_common.sh

rm -fr /opt/java/eclipse
rm -fr ~/.eclipse

download https://download.eclipse.org/technology/epp/downloads/release/2023-03/R/eclipse-jee-2023-03-R-linux-gtk-x86_64.tar.gz

sudo tar fxz data/eclipse-jee-2023-03-R-linux-gtk-x86_64.tar.gz -C /opt/java

#sudo cp data/org.eclipse.ui.ide_3.12.2.v20161115-1450.jar /opt/java/eclipse/plugins

download https://github.com/srasul/Eclipse-Bulk-Import/raw/master/BulkImportPlugin_1.0.0.jar

sudo mv data/BulkImportPlugin_1.0.0.jar /opt/java/eclipse/plugins

echo "[Desktop Entry]" > /usr/share/applications/eclipse.desktop
echo "Exec=/opt/java/eclipse/eclipse" >> /usr/share/applications/eclipse.desktop
echo "Icon=/opt/java/eclipse/icon.xpm" >> /usr/share/applications/eclipse.desktop
echo "Name=Eclipse" >> /usr/share/applications/eclipse.desktop
echo "Terminal=false" >> /usr/share/applications/eclipse.desktop
echo "Type=Application" >> /usr/share/applications/eclipse.desktop