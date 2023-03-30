#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

#
# https://k3d.io/v5.4.9/#install-specific-release
#

function main {
wget -q -O - https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | TAG=v4.4.8 bash
}

main