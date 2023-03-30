#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

#
# https://goteleport.com/download/
#

function main {
    download https://goteleport.com/static/install.sh | bash ./install.sh -s 11.3.2
}

main
