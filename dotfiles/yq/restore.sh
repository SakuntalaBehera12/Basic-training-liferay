#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

#
# https://www.cyberithub.com/how-to-install-yq-command-line-tool-on-linux-in-5-easy-steps
#

download https://github.com/mikefarah/yq/releases/latest/download/yq_linux_amd64

chmod a+x data/yq_linux_amd64

cp data/yq_linux_amd64 /usr/local/bin/yq