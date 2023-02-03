#!/bin/bash

#
# https://minikube.sigs.k8s.io/docs/start/#what-youll-need
#

curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-latest.x86_64.rpm
dnf_install ./minikube-latest.x86_64.rpm