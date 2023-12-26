#!/bin/bash

SEEDER_CACHE_DIR=$(dirname ${BASH_SOURCE[0]})/seeder/cache

function dnf_add_repo {
	repo_name=$(basename ${1})

	if [ ! -e /etc/yum.repos.d/${repo_name} ]
	then
		dnf config-manager --add-repo=${1}
	fi
}

function dnf_erase {
	for rpm_name in "$@"
	do

		#
		# https://serverfault.com/questions/654765/how-to-fix-a-function-in-bash-that-checks-if-an-rpm-package-is-installed
		#

		if rpm -q ${rpm_name} &> /dev/null
		then
			dnf -qy erase ${@}

			return 0
		fi
	done
}

function dnf_install {
	for rpm_name in "$@"
	do
		if ! rpm -q ${rpm_name} &> /dev/null
		then
			dnf -qy install ${@}

			return 0
		fi
	done
}

function dnf_install_nogpgcheck {
	for rpm_name in "$@"
	do
		if ! rpm -q ${rpm_name} &> /dev/null
		then
			dnf -qy --nogpgcheck install ${@}

			return 0
		fi
	done
}

function download {
	if [[ ! "$(which wget)" ]]
	then
		fatal "Please install wget."
	fi

	local file_url=$1

	local file_name

	if [[ -z ${2} ]]
	then
		file_name=${1##*/}
	else
		file_name=${2}
	fi

	run_as_me mkdir -p ${SEEDER_CACHE_DIR}

	local cache_file=${SEEDER_CACHE_DIR}/${file_name}

	if [ ! -e ${cache_file} ]
	then
		echo ""
		echo "Downloading ${file_url}."
		echo ""

		rm -f ${SEEDER_CACHE_DIR}/.downloading

		run_as_me wget --no-verbose --output-document=${SEEDER_CACHE_DIR}/.downloading ${file_url} || return 1

		mv ${SEEDER_CACHE_DIR}/.downloading ${cache_file}
	fi

	local cache_log_file=${SEEDER_CACHE_DIR}/../cache.log

	run_as_me touch ${cache_log_file}

	if ! grep -q "${file_name}=${file_url}" ${cache_log_file}
	then
		run_as_me echo -en "${file_name}=${file_url}" >> ${cache_log_file}

		run_as_me LC_COLLATE=C sort ${cache_log_file} > ${cache_log_file}.sorted

		chown me:me ${cache_log_file}.sorted

		run_as_me mv ${cache_log_file}.sorted ${cache_log_file}
	fi
}

function get_flag_value {
	for flag in ${@}
	do
		if [[ ${flag} == **--${1}=** ]]
		then

			#
			# https://superuser.com/questions/434507/how-to-find-the-index-of-a-word-in-a-string-in-bash
			#

			#
			# --os-hostname=hello--
			#

			local flag_value=${flag/*=/}

			#
			# hello--
			#

			flag_value=${flag_value/--*/}

			#
			# hello
			#

			echo "${flag_value}"
		fi
	done
}

function me_restore_from_original {
	if [ -e ${1}.original ]
	then
		run_as_me cp ${1}.original ${1}
	else
		run_as_me cp ${1} ${1}.original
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
	if ! rpm --query ${1} &> /dev/null
	then
		download ${2} ${3}

		local file_name

		if [[ -z ${3} ]]
		then
			file_name=${2##*/}
		else
			file_name=${3}
		fi

		local file_extension=${file_name##*.}

		if [ "${file_extension}" == "rpm" ]
		then
			rpm --install --nodigest ${SEEDER_CACHE_DIR}/${file_name}
		fi
	fi
}

function rpm_install_file {
	if ! rpm --query ${1} &> /dev/null
	then
		rpm --install ${2}
	fi
}

function run_as_me {
	if [ $(whoami) == "me" ]
	then
		"$@"
	else
		sudo -g me -u me "$@"
	fi
}

function run_as_me_with_ssh {
	sshpass -p madeofdust ssh  -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -q me@localhost $@
}