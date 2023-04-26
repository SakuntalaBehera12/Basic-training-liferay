#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

function install_google_cloud_cli {

	#
	# https://cloud.google.com/sdk/docs/install#installation_instructions
	#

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

function install_k3d {
	#
	# https://k3d.io/v5.4.9/#install-specific-release
	#

	wget -q -O - https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | TAG=v4.4.8 bash
}

function install_kubectl {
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

function install_minikube {

	#
	# https://minikube.sigs.k8s.io/docs/start/#what-youll-need
	#

	rpm_install minikube https://storage.googleapis.com/minikube/releases/latest/minikube-latest.x86_64.rpm	
}

function install_teleport {

	#
	# https://goteleport.com/download
	#

	download https://goteleport.com/static/install.sh | bash ./install.sh -s 11.3.2
}

function install_telepresence {

	#
	# https://www.telepresence.io/docs/latest/quick-start
	#

	curl -fL https://app.getambassador.io/download/tel2/linux/amd64/latest/telepresence

	cp telepresence /usr/local/bin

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