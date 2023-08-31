#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

#
# https://forum.sublimetext.com/t/fedora-25-sublime-text-3-install/24911/2
#

rm -fr /home/me/.config/sublime-text/*
rm -fr /opt/sublime_text

download https://download.sublimetext.com/sublime_text_build_4152_x64.tar.xz

tar fx ${SEEDER_CACHE_DIR}/sublime_text_build_4152_x64.tar.xz -C /opt

#
# Add desktop shortcut.
#

cp /opt/sublime_text/sublime_text.desktop /usr/share/applications

sed -i "s@Icon=sublime-text@Icon=/opt/sublime_text/Icon/256x256/sublime-text.png@" /usr/share/applications/sublime_text.desktop

#
# Register license.
#

run_as_me mkdir -p /home/me/.config/sublime-text/Local

run_as_me cp data/License.sublime_license /home/me/.config/sublime-text/Local

#
# Install Pretty JSON.
#

#if [ ! -e "data/Pretty JSON" ]
#then
#	run_as_me git clone --branch st4 --depth 1 https://github.com/dzhibas/SublimePrettyJson.git "data/Pretty JSON"
#fi

download https://github.com/dzhibas/SublimePrettyJson/archive/refs/heads/st4.zip SublimePrettyJson-52208106768481d1bd64f095ef80ed8eebfe4551.zip

run_as_me mkdir -p /home/me/.config/sublime-text/Packages

#run_as_me cp -fr "data/Pretty JSON" /home/me/.config/sublime-text/Packages

run_as_me unzip -q ${SEEDER_CACHE_DIR}/SublimePrettyJson-52208106768481d1bd64f095ef80ed8eebfe4551.zip -d /home/me/.config/sublime-text/Packages

run_as_me mv /home/me/.config/sublime-text/Packages/SublimePrettyJson-st4 "/home/me/.config/sublime-text/Packages/Pretty JSON"

#
# Copy settings.
#

run_as_me mkdir -p /home/me/.config/sublime-text/Packages/User

run_as_me cp data/*.sublime-keymap /home/me/.config/sublime-text/Packages/User
run_as_me cp data/*.sublime-settings /home/me/.config/sublime-text/Packages/User