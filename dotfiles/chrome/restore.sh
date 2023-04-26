#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

function install_chrome_stable {

	#
	# https://www.if-not-true-then-false.com/2010/install-google-chrome-with-yum-on-fedora-red-hat-rhel
	#

	echo "[google-chrome]" > /etc/yum.repos.d/google-chrome.repo
	echo "baseurl=http://dl.google.com/linux/chrome/rpm/stable/\$basearch" >> /etc/yum.repos.d/google-chrome.repo
	echo "enabled=1" >> /etc/yum.repos.d/google-chrome.repo
	echo "gpgcheck=1" >> /etc/yum.repos.d/google-chrome.repo
	echo "gpgkey=https://dl-ssl.google.com/linux/linux_signing_key.pub" >> /etc/yum.repos.d/google-chrome.repo
	echo "name=google-chrome - \$basearch" >> /etc/yum.repos.d/google-chrome.repo

	rpm --import https://dl-ssl.google.com/linux/linux_signing_key.pub

	dnf_install google-chrome-stable
}

function install_chromium_version {
	if [ -e /opt/chromium/${2} ]
	then
		return
	fi

	#
	# https://commondatastorage.googleapis.com/chromium-browser-snapshots/index.html
	#

	local file_name="Linux_x64%2F${3}%2Fchrome-linux.zip?alt=media"

	download "https://www.googleapis.com/download/storage/v1/b/chromium-browser-snapshots/o/${file_name}"

	mkdir -p /opt/chromium

	unzip -q data/${file_name} -d /opt/chromium

	mv /opt/chromium/chrome-linux /opt/chromium/${2}

	echo "[Desktop Entry]" > /usr/share/applications/chromium-${1}.desktop
	echo "Exec=/opt/chromium/${2}/chrome" >> /usr/share/applications/chromium-${1}.desktop
	echo "Icon=/opt/chromium/${2}/product_logo_48.png" >> /usr/share/applications/chromium-${1}.desktop
	echo "Name=Chromium ${1}" >> /usr/share/applications/chromium-${1}.desktop
	echo "Terminal=false" >> /usr/share/applications/chromium-${1}.desktop
	echo "Type=Application" >> /usr/share/applications/chromium-${1}.desktop
}

function main {
	install_chrome_stable

	install_chromium_version 100 100.0.4896.0 972765
	#install_chromium_version 111 111.0.5563.64 1097615
	#install_chromium_version 113 113.0.5638.0 111430
}

main