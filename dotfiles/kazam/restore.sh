#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

run_as_me pip install kazam --no-warn-script-location --quiet

cat <<EOF > /usr/share/applications/kazam.desktop
[Desktop Entry]
Exec=kazam
Icon=kazam
Name=Kazam
Terminal=false
Type=Application
EOF