#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

#
# https://www.cyberithub.com/how-to-install-yq-command-line-tool-on-linux-in-5-easy-steps
#

download https://github.com/mikefarah/yq/releases/download/v4.35.1/yq_linux_amd64 yq_4.35.1_linux_amd64

cp ${SEEDER_CACHE_DIR}/yq_4.35.1_linux_amd64 /usr/local/bin/yq

chmod a+x /usr/local/bin/yq