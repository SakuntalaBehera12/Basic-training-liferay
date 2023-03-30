#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

#
# https://kubernetes.io/docs/tasks/tools/install-kubectl-linux/#install-using-native-package-management
#

function main {
    cat <<EOF | sudo tee /etc/yum.repos.d/kubernetes.repo
[kubernetes]
name=Kubernetes
baseurl=https://packages.cloud.google.com/yum/repos/kubernetes-el7-\$basearch
enabled=1
gpgcheck=1
gpgkey=https://packages.cloud.google.com/yum/doc/rpm-package-key.gpg
EOF
    dnf_install kubectl
}

main
