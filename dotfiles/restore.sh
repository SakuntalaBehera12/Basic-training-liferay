#!/bin/bash

source /home/me/dev/projects/liferay-basic-training/dotfiles/_common.sh

function disable_proxy {
	if [[ ${@} == **--do-not-use-squid--** ]]
	then
		return
	fi

	unset http_proxy
	unset https_proxy

	rm -f /etc/pki/ca-trust/source/anchors/seeder.crt

	update-ca-trust
}

function enable_proxy {
	if [[ ${@} == **--do-not-use-squid--** ]]
	then
		return
	fi

	local seeder_ip=$(get_flag_value seeder-ip ${@})

	export http_proxy=http://${seeder_ip}:3128
	export https_proxy=http://${seeder_ip}:3129

	mv /tmp/seeder.crt /etc/pki/ca-trust/source/anchors

	chmod 0400 /etc/pki/ca-trust/source/anchors/seeder.crt

	update-ca-trust
}

function main {
	enable_proxy ${@}

	chattr -a /home/me/.config

	restore_packages ${@}

	chattr +a /home/me/.config

	disable_proxy ${@}

	rm -f /home/me/.bash_history
	rm -f /root/.bash_history

	#sudo shutdown -r now
}

function restore_package {
	echo ""
	echo "Restoring ${1}."
	echo ""

	cd /home/me/dev/projects/liferay-basic-training/dotfiles/${1}

	#
	# https://unix.stackexchange.com/questions/68322/how-can-i-remove-an-element-from-an-array-completely
	#

	./restore.sh ${@:2}

	echo ""
	echo "Restored ${1}."
	echo ""
}

function restore_packages {
	package_names=(
		os
		#
		java
		#
		1password
		anydesk
		battery
		brave
		burpsuite
		chrome
		clipgrab
		cloud
		dbeaver
		design
		docker
		eclipse
		edge
		etcher
		idea
		firefox
		flameshot
		javascript
		jmeter
		kazam
		kvm
		lazygit
		libreoffice
		liferaydeveloperstudio
		liferaypatcher
		#lutris
		mysql
		netbeans
		ngrok
		postman
		qemu
		skype
		slack
		smartgit
		sublime
		virtualbox
		vlc
		vpn
		vscode
		yq
		zoom
		#
		liferayportalbenchmarks
		#
		sentinelone
	)

	for package_name in ${package_names[@]}
	do
		if [[ ${@} == **--only-** ]]
		then
			if [[ ${@} == **--only-${package_name}--** ]]
			then
				restore_package ${package_name} ${@}
			fi
		elif [[ ${@} == **--skip-${package_name}--** ]]
		then
			continue
		else
			restore_package ${package_name} ${@}
		fi
	done
}

main ${@}