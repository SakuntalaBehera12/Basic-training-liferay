#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

restore_from_original /etc/dnf/dnf.conf

echo "exclude=mysql-community-server" >> /etc/dnf/dnf.conf

rpm_install mysql80-community-release https://dev.mysql.com/get/mysql80-community-release-fc$(rpm -E %fedora)-1.noarch.rpm

dnf_install mysql-community-client mysql-workbench-community

cp data/client.cnf /etc/my.cnf.d