#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

rm -fr /opt/burpsuite

download "https://portswigger-cdn.net/burp/releases/download?product=community&type=Linux&version=2023.9.2" burpsuite_community_linux_v2023_9_2.sh

chmod +x ${SEEDER_CACHE_DIR}/burpsuite_community_linux_v2023_9_2.sh

#
# https://forum.portswigger.net/thread/silent-install-54f05f48c242361376d9c
#

#${SEEDER_CACHE_DIR}/burpsuite_community_linux_v2023_9_2.sh /?

${SEEDER_CACHE_DIR}/burpsuite_community_linux_v2023_9_2.sh -dir /opt/burpsuite -q