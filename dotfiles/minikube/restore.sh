#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

#
# https://minikube.sigs.k8s.io/docs/start/#what-youll-need
#

rpm_install minikube https://storage.googleapis.com/minikube/releases/latest/minikube-latest.x86_64.rpm