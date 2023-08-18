#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

function install_google_cloud_cli {

	#
	# https://cloud.google.com/sdk/docs/install#installation_instructions
	#

	cat <<EOF > /etc/yum.repos.d/google-cloud-sdk.repo
[google-cloud-cli]
baseurl=https://packages.cloud.google.com/yum/repos/cloud-sdk-el8-x86_64
enabled=1
gpgcheck=1
gpgkey=https://packages.cloud.google.com/yum/doc/rpm-package-key.gpg
name=Google Cloud CLI
repo_gpgcheck=0
EOF

	dnf_install google-cloud-cli
}

function install_k3d {

	#
	# https://k3d.io/v5.5.2/#install-specific-release
	#

	wget -q -O - https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | TAG=v5.5.2 bash
}

function install_kubectl {
	cat <<EOF > /etc/yum.repos.d/kubernetes.repo
[kubernetes]
baseurl=https://packages.cloud.google.com/yum/repos/kubernetes-el7-\$basearch
enabled=1
gpgcheck=1
gpgkey=https://packages.cloud.google.com/yum/doc/rpm-package-key.gpg
name=Kubernetes
EOF

	dnf_install kubectl
}

function install_minikube {

	#
	# https://minikube.sigs.k8s.io/docs/start/#what-youll-need
	#

	rpm_install minikube https://storage.googleapis.com/minikube/releases/v1.31.2/minikube-latest.x86_64.rpm minikube-1.31.2.x86_64.rpm
}

function install_teleport {

	#
	# https://goteleport.com/download
	#

	#curl -Ls https://goteleport.com/static/install.sh | bash -s 13.3.4
	rpm_install teleport https://get.gravitational.com/teleport-13.3.4-1.x86_64.rpm
}

function install_telepresence {

	#
	# https://www.telepresence.io/docs/latest/quick-start
	#

	#download https://app.getambassador.io/download/tel2/linux/amd64/latest/telepresence
	download https://app.getambassador.io/download/tel2/linux/amd64/2.14.2/telepresence telepresence-2.14.2

	cp ${SEEDER_CACHE_DIR}/telepresence-2.14.2 /usr/local/bin/telepresence

	chmod a+x /usr/local/bin/telepresence
}

function main {
	install_google_cloud_cli
	install_k3d
	install_kubectl
	install_minikube
	install_teleport
	install_telepresence
}

main