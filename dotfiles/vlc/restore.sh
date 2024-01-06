#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

#
# https://www.reddit.com/r/Fedora/comments/18pvap2/hostile_takeover_of_vlc_package_in_fedora_39
#

dnf_install libavcodec-freeworld vlc vlc-plugin-ffmpeg vlc-plugin-gstreamer

restore_from_original /usr/share/applications/vlc.desktop

sed -i "s/VLC media player/VLC Media Player/" /usr/share/applications/vlc.desktop