#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

#
# See os/restore.sh#customize_dnf where mysql-community-server is excluded.
#

#
# https://dev.mysql.com/downloads/repo/yum
#

rpm_install mysql-workbench https://cdn.mysql.com//Downloads/MySQLGUITools/mysql-workbench-community-8.0.38-1.fc$(rpm -E %fedora).x86_64.rpm

dnf_install mysql-community-client

cp data/client.cnf /etc/my.cnf.d