#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

#
# See os/restore.sh#customize_dnf where mysql-community-server is excluded.
#

#
# https://dev.mysql.com/downloads/repo/yum
#

rpm_install mysql84-community-release https://repo.mysql.com/mysql84-community-release-fc$(rpm -E %fedora)-1.noarch.rpm

dnf_install mysql-community-client
#dnf_install mysql-workbench-community

cp data/client.cnf /etc/my.cnf.d