#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

function main {

	#
	# https://computingforgeeks.com/how-to-install-kvm-on-fedora
	#

	dnf_install \
		bridge-utils \
		guestfs-tools \
		libguestfs-tools \
		libvirt \
		libvirt-devel \
		qemu-kvm \
		virt-install \
		virt-manager \
		virt-top

	systemctl enable libvirtd

	systemctl start libvirtd

	#
	# https://blog.wikichoon.com/2016/01/polkit-password-less-access-for-libvirt.html
	#

	usermod --append --groups libvirt me

	#
	# https://github.com/quickemu-project/quickemu
	#

	dnf_install edk2-tools lsb procps qemu spice-gtk-tools

	rm -fr /opt/quickemu*

	download https://github.com/quickemu-project/quickemu/archive/refs/tags/4.9.2.zip quickemu-4.9.2.zip

	unzip -q ${SEEDER_CACHE_DIR}/quickemu-4.9.2.zip -d /opt

	ln -s /opt/quickemu-4.9.2 /opt/quickemu
}

main