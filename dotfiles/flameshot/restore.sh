#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

dnf_install flameshot

restore_from_original /usr/share/applications/org.flameshot.Flameshot.desktop

sed -i "s@Exec=flameshot@Exec=env HOME=/home/me/.liferay-device/me flameshot gui@" /usr/share/applications/org.flameshot.Flameshot.desktop