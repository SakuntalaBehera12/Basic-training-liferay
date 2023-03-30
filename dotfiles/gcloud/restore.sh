#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

#
# https://cloud.google.com/sdk/docs/install#installation_instructions
#

function main {
    sudo tee -a /etc/yum.repos.d/google-cloud-sdk.repo <<EOM
[google-cloud-cli]
name=Google Cloud CLI
baseurl=https://packages.cloud.google.com/yum/repos/cloud-sdk-el8-x86_64
enabled=1
gpgcheck=1
repo_gpgcheck=0
gpgkey=https://packages.cloud.google.com/yum/doc/rpm-package-key.gpg
EOM
    dnf_install google-cloud-cli
}

main