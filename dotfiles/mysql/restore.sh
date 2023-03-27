#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

#
# See os/restore.sh#customize_dnf where mysql-community-server is excluded.
#

rpm_install mysql80-community-release https://repo.mysql.com/mysql80-community-release-fc$(rpm -E %fedora)-1.noarch.rpm



https://repo.mysql.com/mysql80-community-release-fc37-1.noarch.rpm

dnf_install mysql-community-client mysql-workbench-community

cp data/client.cnf /etc/my.cnf.d