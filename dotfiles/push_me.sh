#!/bin/bash

PUSH_ME_SSH_FLAGS="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -q"

declare -A ROOT_PASSWORDS

function authorize_ssh {
	if [ ! -e ~/.ssh/liferay_seeder.pub ]
	then
		echo "No public key exists at ~/.ssh/liferay_seeder.pub."

		exit
	fi

	echo "Authorizing ${1}@${2}."

	local id_rsa_pub_content=$(head -n 1 ~/.ssh/liferay_seeder.pub)

	bash -c "sshpass -p madeofdust ssh ${PUSH_ME_SSH_FLAGS} ${1}@${2} 'mkdir -p ~/.ssh && chmod 700 ~/.ssh && echo \"${id_rsa_pub_content}\" > ~/.ssh/authorized_keys && chmod 640 ~/.ssh/authorized_keys && mkdir -p /home/me/dev/projects'"

	local sshpass_exit_code=$?

	if [ ${sshpass_exit_code} -gt 0 ]
	then
		echo "Unable to connect to ${1}@${2}."

		exit
	fi

	if [ ${1} == "root" ]
	then
		local root_password=$(echo ${RANDOM} | md5sum | head -c 30)

		ROOT_PASSWORDS[{$2}]=${root_password}

		#echo ${root_password}

		bash -c "sshpass -p madeofdust ssh ${PUSH_ME_SSH_FLAGS} ${1}@${2} 'echo \"root:${root_password}\" | chpasswd'"
	fi
}

function fix_git_configs {

	#
	# TODO Remove this method when is_brian is removed because all seeders are
	# "me" and do not have a work directory for liferay-portal
	#

	ssh ${PUSH_ME_SSH_FLAGS} me@${1} "sed -i '/work-dir = \/home\/brian\/dev\/work\/github\/liferay-portal/d' /home/me/dev/projects/liferay-portal/.git/config"
	ssh ${PUSH_ME_SSH_FLAGS} me@${1} "sed -i '/work-dir = \/home\/me\/dev\/work\/github\/liferay-portal/d' /home/me/dev/projects/liferay-portal/.git/config"

	ssh ${PUSH_ME_SSH_FLAGS} me@${1} sed -i s@/github/@/@g /home/me/dev/projects/liferay-portal-ee/.git/config
	ssh ${PUSH_ME_SSH_FLAGS} me@${1} sed -i s@/home/brian@/home/me@g /home/me/dev/projects/liferay-portal-ee/.git/config
}

function is_brian {
	if [[ ! $(whoami) == "brian" ]]
	then
		return 1
	fi
}

function main {
	local flags=""
	local ips=()

	for arg in ${@}
	do
		if [[ ${arg} == *--* ]]
		then
			flags="${flags} ${arg}--"
		else
			ips+=(${arg})
		fi
	done

	for ip in ${ips[@]}
	do
		echo ""

		authorize_ssh me ${ip}
		authorize_ssh root ${ip}
	done

	#--only-os
	#--os-hostname=ryzen-5900hx-rec-1
	#--skip-liferay-repos
	#--skip-sentinelone
	#--update-repos

	if [[ ${flags} == **--update-repos--** ]]
	then
		if ! is_brian
		then
			/home/me/dev/projects/update_repositories
		fi
	fi

	for ip in ${ips[@]}
	do
		echo ""
		ssh ${PUSH_ME_SSH_FLAGS} me@${ip} echo "Updating \$HOSTNAME at ${ip}."
		echo ""

		sync_repository ${ip} git-tools
		sync_repository ${ip} liferay-basic-training

		local root_password=${ROOT_PASSWORDS[{$ip}]}

		ssh ${PUSH_ME_SSH_FLAGS} me@${ip} "sed -i 's@madeofdust@${root_password}@g' /home/me/dev/projects/liferay-basic-training/dotfiles/_common.sh"

		ssh ${PUSH_ME_SSH_FLAGS} root@${ip} /home/me/dev/projects/liferay-basic-training/dotfiles/restore.sh ${flags}

		ssh ${PUSH_ME_SSH_FLAGS} me@${ip} "cd /home/me/dev/projects/liferay-basic-training/dotfiles && git checkout -q _common.sh"

		if [[ ${flags} != **--skip-liferay-repos--** ]]
		then
			sync_repository ${ip} liferay-learn
			sync_repository ${ip} liferay-portal
			sync_repository ${ip} liferay-portal-ee

			fix_git_configs ${ip}

			ssh ${PUSH_ME_SSH_FLAGS} me@${ip} /home/me/dev/projects/prepare_repositories
		fi

		#
		# Sync my personal dotfiles repository (not to be confused with the
		# dotfiles directory inside the liferay-basic-training repository)
		#

		#sync_repository ${ip} dotfiles
	done
}

function sync_repository {
	echo "Syncing ${2}."

	local projects_dir="/home/me/dev/projects"

	if is_brian
	then
		projects_dir="/home/brian/dev/projects/github"
	fi

	if [ -e ${projects_dir}/${2} ]
	then
		rsync -a -e "ssh ${PUSH_ME_SSH_FLAGS}" --delete --exclude *.brian.* --exclude *.me.* ${projects_dir}/${2} me@${1}:/home/me/dev/projects
	fi
}

main "${@}"