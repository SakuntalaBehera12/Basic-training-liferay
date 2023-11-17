#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

pip install kazam

cat <<EOF > /usr/share/applications/kazam.desktop
[Desktop Entry]
Exec=kazam
Icon=kazam
Name=Kazam
Terminal=false
Type=Application
EOF