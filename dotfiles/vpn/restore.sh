#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

function install_liferay_vpn {
	cp data/liferay_vpn /usr/local/bin

	run_as_me mkdir -p /home/me/.liferay-device/vpn

	run_as_me cp data/LAX.conf /home/me/.liferay-device/vpn
}

function install_openvpn {
	dnf -qy copr enable dsommers/openvpn3

	dnf_install openvpn openvpn3-client

	echo "ALL ALL=NOPASSWD: /usr/bin/openvpn3" > /etc/sudoers.d/openvpn
	echo "ALL ALL=NOPASSWD: /usr/sbin/openvpn" >> /etc/sudoers.d/openvpn
}

function install_perimeter_81 {

	#
	# https://support.perimeter81.com/docs/downloading-the-agent
	#

	rpm_install perimeter81 https://static.perimeter81.com/agents/linux/Perimeter81_8.0.4.735-fedora.rpm
}

function install_vpnc {
	echo "ALL ALL=NOPASSWD: /usr/sbin/vpnc" > /etc/sudoers.d/vpnc
	echo "ALL ALL=NOPASSWD: /usr/sbin/vpnc-disconnect" > /etc/sudoers.d/vpnc-disconnect
}

function main {
	install_liferay_vpn
	install_openvpn
	install_perimeter_81
	install_vpnc
}

main