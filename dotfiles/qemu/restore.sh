#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

function main {

	#
	# https://github.com/quickemu-project/quickemu
	#

	dnf_install edk2-tools lsb procps qemu socat spice-gtk-tools

	rm -fr /opt/quickemu*

	#
	# https://github.com/quickemu-project/quickemu/issues/973
	# https://www.reddit.com/r/Fedora/comments/1cf5jpu/switching_from_wget_to_wget2_suddenly_in_fedora
	#

	#download https://github.com/quickemu-project/quickemu/archive/refs/tags/4.9.2.zip quickemu-4.9.2.zip

	local version=bad6ad7cd74574736532129f497f7329b8124281

	download https://codeload.github.com/quickemu-project/quickemu/zip/${version} quickemu-${version}.zip

	unzip -q ${SEEDER_CACHE_DIR}/quickemu-${version}.zip -d /opt

	ln -s /opt/quickemu-${version} /opt/quickemu

	#
	# Download and start macOS Ventura.
	#

	#quickget macos ventura

	#quickemu --vm macos-ventura.conf

	#
	# Download and start Windows 11.
	#

	#quickget windows 11 "English (United States)"

	#quickemu --vm windows-11-English-United-States.conf
}

main