#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

function main {

	#
	# https://www.cyberithub.com/how-to-install-yq-command-line-tool-on-linux-in-5-easy-steps
	#

	local yq_version=4.40.5

	download https://github.com/mikefarah/yq/releases/download/v${yq_version}/yq_linux_amd64 yq_${yq_version}_linux_amd64

	cp ${SEEDER_CACHE_DIR}/yq_${yq_version}_linux_amd64 /usr/local/bin/yq

	chmod a+x /usr/local/bin/yq
}

main