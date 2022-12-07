#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

dnf_install openvpn

echo "me ALL= /usr/sbin/openvpn" > /etc/sudoers.d/openvpn

echo "me ALL= /usr/sbin/vpnc" > /etc/sudoers.d/vpnc
echo "me ALL= /usr/sbin/vpnc-disconnect" > /etc/sudoers.d/vpnc-disconnect