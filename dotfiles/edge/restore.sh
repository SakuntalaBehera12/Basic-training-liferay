#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

#
# https://www.linuxcapable.com/install-microsoft-edge-on-fedora-linux/
#

rpm --import https://packages.microsoft.com/keys/microsoft.asc

dnf_add_repo https://packages.microsoft.com/yumrepos/edge

dnf_install microsoft-edge-stable