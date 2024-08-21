#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

function install_cisco_anyconnect {
	download http://www.hostwaydcs.com/CISCO/AnyConnect/anyconnect-linux64-4.10.05095-predeploy-rpm-k9.tar.gz

	tar fxz ${SEEDER_CACHE_DIR}/anyconnect-linux64-4.10.05095-predeploy-rpm-k9.tar.gz -C data

	rpm_install_file cisco-anyconnect-dart data/cisco-anyconnect-dart-4.10.05095-1.x86_64.rpm
	rpm_install_file cisco-anyconnect-vpn data/cisco-anyconnect-vpn-4.10.05095-1.x86_64.rpm

	rm -f data/*.rpm
	rm -f data/CiscoSystemsInc.pgp

	#
	# There seems to be an RPM lock after installing Cisco AnyConnect.
	#

	sleep 60
}

function install_ctirix_workspace {
	dnf_install webkit2gtk3

	rpm_install ctirix_workspace https://storage.googleapis.com/lfr-citrix-workspace/ICAClient-rhel-24.5.0.76-0.x86_64.rpm
}

function install_fortinet {

	#
	# https://docs.fortinet.com/document/forticlient/7.4.0/linux-release-notes/213138/install-forticlient-linux-from-repo-fortinet-com
	#

	dnf_add_repo https://repo.fortinet.com/repo/forticlient/7.4/centos/8/os/x86_64/fortinet.repo

	dnf_install forticlient

	#
	# https://askubuntu.com/questions/1305895/cant-stop-forticlient-vpn-from-starting-on-startup
	#

	systemctl stop forticlient

	systemctl disable forticlient

	rm -f /etc/xdg/autostart/Fortitray.desktop
}

function install_liferay_vpn {
	cp data/liferay_vpn /usr/local/bin

	run_as_me mkdir -p /home/me/.liferay-device/vpn

	rm -f /home/me/.liferay-device/vpn/LAX.conf
}

function install_openconnect {
	dnf_install openconnect

	echo "ALL ALL=NOPASSWD: /usr/sbin/openconnect" > /etc/sudoers.d/openconnect
}

function install_openvpn {

	#
	# https://download.copr.fedorainfracloud.org/results/dsommers
	#

	#dnf -qy copr enable dsommers/openvpn3
	dnf -qy copr enable dsommers/openvpn3-devsnapshots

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

function install_pritunl_client_electron {

	cat <<EOF > /etc/yum.repos.d/pritunl.repo 
[pritunl]
baseurl=https://repo.pritunl.com/stable/yum/fedora/39/
gpgcheck=1
enabled=1
name=Pritunl Stable Repository
EOF

	gpg --keyserver hkp://keyserver.ubuntu.com --recv-keys 7568D9BB55FF9E5287D586017AE645C0CF8E292A

	gpg --armor --export 7568D9BB55FF9E5287D586017AE645C0CF8E292A > key.tmp; rpm --import key.tmp; rm -f key.tmp

	dnf install pritunl-client-electron


}

function install_vpnc {
	echo "ALL ALL=NOPASSWD: /usr/sbin/vpnc" > /etc/sudoers.d/vpnc
	echo "ALL ALL=NOPASSWD: /usr/sbin/vpnc-disconnect" > /etc/sudoers.d/vpnc-disconnect
}

function main {
	install_cisco_anyconnect
	install_ctirix_workspace
	install_fortinet
	install_liferay_vpn
	install_openconnect
	install_openvpn
	#install_perimeter_81
	install_pritunl_client_electron
	install_vpnc
}

main