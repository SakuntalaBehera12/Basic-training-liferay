#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

rm -f /home/me/burpsuite_community_linux*

download https://portswigger-cdn.net/burp/releases/download?product=community&version=2023.7.2&type=Linux

cp data/burpsuite_community_linux_v2023_7_2.sh -d /home/me

chmod +x /home/me/burpsuite_community_linux_v2023_7_2.sh