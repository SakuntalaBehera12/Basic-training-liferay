#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

rm -fr /opt/Postman

if [ ! -e data/postman-linux-x64.tar.gz ]
then
	run_as_me mkdir -p data

	run_as_me wget -nv https://dl.pstmn.io/download/latest/linux64 -O data/postman-linux-x64.tar.gz
fi

tar fxz data/postman-linux-x64.tar.gz -C /opt

echo "[Desktop Entry]" > /usr/share/applications/postman.desktop
echo "Exec=/opt/Postman/Postman" >> /usr/share/applications/postman.desktop
echo "Icon=/opt/Postman/app/resources/app/assets/icon.png" >> /usr/share/applications/postman.desktop
echo "Name=Postman" >> /usr/share/applications/postman.desktop
echo "Terminal=false" >> /usr/share/applications/postman.desktop
echo "Type=Application" >> /usr/share/applications/postman.desktop