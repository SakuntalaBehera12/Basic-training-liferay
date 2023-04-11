#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

function install_liferay_vpn {
	cp data/liferay_vpn /usr/local/bin

	run_as_me mkdir -p /home/me/.liferay-device/vpn

	run_as_me cp data/LAX.conf /home/me/.liferay-device/vpn/LAX.conf
}

function install_openvpn {
	dnf -y copr enable dsommers/openvpn3

	dnf_install openvpn openvpn3-client

	echo "me ALL= /usr/sbin/openvpn" > /etc/sudoers.d/openvpn
}

function install_vpnc {
	echo "me ALL= /usr/sbin/vpnc" > /etc/sudoers.d/vpnc
	echo "me ALL= /usr/sbin/vpnc-disconnect" > /etc/sudoers.d/vpnc-disconnect
}

function main {
	install_liferay_vpn
	install_openvpn
	install_vpnc
}

main