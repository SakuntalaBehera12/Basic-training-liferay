#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

if [ -e /usr/bin/docker ]
then
	echo "Docker is already installed."

	exit 0
fi

#
# https://docs.docker.com/engine/install/fedora
#

dnf_add_repo https://download.docker.com/linux/fedora/docker-ce.repo

dnf_install containerd.io docker-ce docker-ce-cli docker-compose-plugin

#
# https://docs.docker.com/engine/security/rootless
#

if ! lsmod | grep ip_tables &> /dev/null
then
	echo "Load iptables".

	modprobe ip_tables
fi

#
# https://docs.fedoraproject.org/en-US/fedora/latest/system-administrators-guide/kernel-module-driver-configuration/Working_with_Kernel_Modules
#

echo "ip_tables" > /etc/modules-load.d/ip_tables.conf

#
# https://github.com/docker/docs/issues/14491
#

systemctl start sshd

run_as_me_with_ssh /usr/bin/dockerd-rootless-setuptool.sh install

run_as_me_with_ssh systemctl --user start docker

run_as_me_with_ssh systemctl --user enable docker

loginctl enable-linger me

echo "vm.max_map_count=262144" > /etc/sysctl.d/docker-elasticsearch.conf

echo "net.ipv4.ip_unprivileged_port_start=0" > /etc/sysctl.d/docker-rootless.conf
echo "net.ipv4.ping_group_range=0 2147483647" >> /etc/sysctl.d/docker-rootless.conf

sysctl --system