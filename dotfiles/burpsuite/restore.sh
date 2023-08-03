#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

rm -fr /opt/burpsuite

download "https://portswigger-cdn.net/burp/releases/download?product=community&type=Linux&version=2023.7.2" burpsuite_community_linux_v2023_7_2.sh

chmod +x data/burpsuite_community_linux_v2023_7_2.sh

#
# https://forum.portswigger.net/thread/silent-install-54f05f48c242361376d9c
#

#data/burpsuite_community_linux_v2023_7_2.sh /?

data/burpsuite_community_linux_v2023_7_2.sh -dir /opt/burpsuite -q