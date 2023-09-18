#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

dnf -qy remove VirtualBox-*

dnf -qy install "kernel-devel-uname-r == $(uname -r)"

dnf_install VirtualBox akmod-VirtualBox

usermod --append --groups vboxusers me