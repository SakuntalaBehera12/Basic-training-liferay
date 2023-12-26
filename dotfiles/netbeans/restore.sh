#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

rm -fr /opt/netbeans

download https://dlcdn.apache.org/netbeans/netbeans/20/netbeans-20-bin.zip

unzip -q ${SEEDER_CACHE_DIR}/netbeans-20-bin.zip -d /opt

echo "[Desktop Entry]" > /usr/share/applications/netbeans.desktop
echo "Exec=/opt/netbeans/bin/netbeans --jdkhome /opt/java/jdk11 %f" >> /usr/share/applications/netbeans.desktop
echo "Icon=/opt/netbeans/nb/netbeans.png" >> /usr/share/applications/netbeans.desktop
echo "Name=NetBeans" >> /usr/share/applications/netbeans.desktop
echo "Terminal=false" >> /usr/share/applications/netbeans.desktop
echo "Type=Application" >> /usr/share/applications/netbeans.desktop