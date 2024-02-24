#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

function main {

	#
	# https://github.com/quickemu-project/quickemu
	#

	dnf_install edk2-tools lsb procps qemu spice-gtk-tools

	rm -fr /opt/quickemu*

	download https://github.com/quickemu-project/quickemu/archive/refs/tags/4.9.2.zip quickemu-4.9.2.zip

	unzip -q ${SEEDER_CACHE_DIR}/quickemu-4.9.2.zip -d /opt

	ln -s /opt/quickemu-4.9.2 /opt/quickemu

	#quickget macos ventura

	#quickemu --vm macos-ventura.conf
}

main