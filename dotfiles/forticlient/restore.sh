#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

#
# https://docs.fortinet.com/document/forticlient/7.4.0/linux-release-notes/213138/install-forticlient-linux-from-repo-fortinet-com
#

dnf_add_repo https://repo.fortinet.com/repo/forticlient/7.4/centos/8/os/x86_64/fortinet.repo

dnf_install forticlient