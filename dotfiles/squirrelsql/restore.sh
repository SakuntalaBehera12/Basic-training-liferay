#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

rm -fr /opt/squirrelsql-4.5.1-optional

download https://sourceforge.net/projects/squirrel-sql/files/1-stable/4.5.1-plainzip/squirrelsql-4.5.1-optional.zip

unzip -q data/squirrelsql-4.5.1-optional.zip -d /opt

echo "[Desktop Entry]" > /usr/share/applications/squirrelsql.desktop
echo "Exec=/opt/java/jdk11/bin/java -jar /opt/squirrelsql-4.5.1-optional/squirrel-sql.jar" >> /usr/share/applications/squirrelsql.desktop
echo "Icon=/opt/squirrelsql-4.5.1-optional/icons/acorn.png" >> /usr/share/applications/squirrelsql.desktop
echo "Name=SQuirreL SQL" >> /usr/share/applications/squirrelsql.desktop
echo "Terminal=false" >> /usr/share/applications/squirrelsql.desktop
echo "Type=Application" >> /usr/share/applications/squirrelsql.desktop