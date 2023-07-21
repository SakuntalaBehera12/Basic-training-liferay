#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

dnf -qy copr enable atim/lazygit

dnf_install lazygit