#!/bin/bash

function dnf_add_repo {
	repo_name=$(basename ${1})

	if [ ! -e /etc/yum.repos.d/${repo_name} ]
	then
		sudo dnf config-manager --add-repo=${1}
	fi
}

function dnf_erase {
	for rpm_name in "$@"
	do
		if [[ ! -z `rpm -aq ${rpm_name}` ]]
		then
			sudo dnf erase -qy ${@}

			return 0
		fi
	done
}

function dnf_install {
	for rpm_name in "$@"
	do
		if [[ -z `rpm -aq ${rpm_name}` ]]
		then
			sudo dnf install -qy ${@}

			return 0
		fi
	done
}

function download {
	if [[ ! "$(which wget)" ]]
	then
		fatal "Please install wget."
	fi

	local file_name=${1##*/}
	local file_url=$1

	if [ ! -e data/${file_name} ]
	then
		mkdir -p data

		echo ""
		echo "Downloading ${file_url}."
		echo ""

		wget -nv ${file_url} -O data/${file_name}
	fi
}

function restore_from_original {
	if [ -e ${1}.original ]
	then
		cp ${1}.original ${1}
	else
		cp ${1} ${1}.original
	fi
}

function rpm_install {
	if [[ -z `rpm -aq ${1}` ]]
	then
		download ${2}

		local file_name=${2##*/}

		local file_extension=${file_name##*.}

		if [ "${file_extension}" == "rpm" ]
		then
			sudo rpm -i --nodigest data/${file_name}

			rm data/${file_name}
		fi
	fi
}

function sudo {
	local user_password=madeofdust

	if [ -n "${LIFERAY_DOTFILES_USER_PASSWORD}" ]
	then
		user_password=${LIFERAY_DOTFILES_USER_PASSWORD}
	fi

	if [ ! -n "${LIFERAY_DOTFILES_USE_PASSWORD_SUDO_SUCCESSFUL}" ] && (echo ${user_password} | /usr/bin/sudo -S ls &>/dev/null)
	then
		LIFERAY_DOTFILES_USE_PASSWORD_SUDO_SUCCESSFUL=true
	else
		LIFERAY_DOTFILES_USE_PASSWORD_SUDO_SUCCESSFUL=false
	fi

	if [ "${LIFERAY_DOTFILES_USE_PASSWORD_SUDO_SUCCESSFUL}" == "true" ]
	then
		echo ${user_password} | /usr/bin/sudo -S "${@}"
	else
		/usr/bin/sudo "${@}"
	fi
}

function sudo_restore_from_original {
	if [ -e ${1}.original ]
	then
		sudo cp ${1}.original ${1}
	else
		sudo cp ${1} ${1}.original
	fi
}