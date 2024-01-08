#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

dnf -qy copr enable atim/lazygit

dnf_install lazygit

run_as_me mkdir -p /home/me/.config/lazygit

run_as_me echo "git:" > /home/me/.config/lazygit/config.yml
run_as_me echo "    autoFetch: false" >> /home/me/.config/lazygit/config.yml