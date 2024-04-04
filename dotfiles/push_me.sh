#!/bin/bash

set -e

PUSH_ME_SSH_FLAGS="-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -q"
SQUID_CONTAINER_NAME="liferay-dotfiles-seeder-squid-2023-11-21"

function authorize_ssh {

	#
	# This function may randomly hang because of 1Password. If that happens,
	# then modify ~/.ssh/config by commenting out IdentityAgent and manually
	# pointing IdentityFile to /home/me/.ssh/liferay_seeder.
	#

	##IdentityAgent /home/me/.1password/agent.sock
	#IdentityFile /home/me/.ssh/liferay_seeder

	if [ ! -e ~/.ssh/liferay_seeder.authorized_keys ] &&
	   [ -e ~/.ssh/liferay_seeder.pub ]
	then
		mv ~/.ssh/liferay_seeder.pub ~/.ssh/liferay_seeder.authorized_keys
	fi

	if [ ! -e ~/.ssh/liferay_seeder.authorized_keys ]
	then
		echo "No authorized keys exists at ~/.ssh/liferay_seeder.authorized_keys."

		exit
	fi

	echo "Authorizing ${1}@${2}."

	local authorized_keys_content=$(cat ~/.ssh/liferay_seeder.authorized_keys)

	bash -c "sshpass -p madeofdust ssh ${PUSH_ME_SSH_FLAGS} ${1}@${2} 'mkdir -p ~/.ssh && chmod 700 ~/.ssh && echo \"${authorized_keys_content}\" > ~/.ssh/authorized_keys && chmod 640 ~/.ssh/authorized_keys && mkdir -p /home/me/dev/projects'"

	local sshpass_exit_code=$?

	if [ ${sshpass_exit_code} -gt 0 ]
	then
		echo "Unable to connect to ${1}@${2}."

		exit
	fi

	if [ ${1} == "root" ]
	then
		local root_password=$(echo ${RANDOM} | md5sum | head -c 30)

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
	local flags="--seeder-ip=$(hostname -I | awk '{print $1}')--"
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

	prepare_seeder_cache

	start_squid ${flags}

	for ip in ${ips[@]}
	do
		authorize_ssh me ${ip}
		authorize_ssh root ${ip}
	done

	#--do-not-use-squid
	#--only-os
	#--os-hostname=ryzen-6900hx-rec-1
	#--skip-check-liferay-device
	#--skip-liferay-repos
	#--skip-sentinelone
	#--update-repos

	if [[ ${flags} == **--update-repos--** ]]
	then
		if ! is_brian
		then
			cp /home/me/dev/projects/liferay-basic-training/dotfiles/os/data/update_repositories /home/me/dev/projects

			/home/me/dev/projects/update_repositories

			cp /home/me/dev/projects/liferay-basic-training/dotfiles/os/data/gc_repositories /home/me/dev/projects

			/home/me/dev/projects/gc_repositories
		fi
	fi

	for ip in ${ips[@]}
	do
		echo ""
		ssh ${PUSH_ME_SSH_FLAGS} me@${ip} echo "Updating \$HOSTNAME at ${ip}."
		echo ""

		sync_repository ${ip} git-tools
		sync_repository ${ip} liferay-basic-training

		if [[ ${flags} != **--skip-liferay-repos--** ]]
		then
			#sync_repository ${ip} liferay-benchmark-ee
			sync_repository ${ip} liferay-docker
			sync_repository ${ip} liferay-learn
			sync_repository ${ip} liferay-lxc
			sync_repository ${ip} liferay-portal
			sync_repository ${ip} liferay-portal-ee
			sync_repository ${ip} liferay-qa-portal-legacy-ee
			sync_repository ${ip} liferay-qa-websites-ee
		fi

		if [ -e /tmp/seeder.crt ]
		then
			scp ${PUSH_ME_SSH_FLAGS} /tmp/seeder.crt me@${ip}:/tmp
		fi

		ssh ${PUSH_ME_SSH_FLAGS} root@${ip} /home/me/dev/projects/liferay-basic-training/dotfiles/restore.sh ${flags}

		if [[ ${flags} != **--skip-liferay-repos--** ]]
		then
			fix_git_configs ${ip}

			ssh ${PUSH_ME_SSH_FLAGS} me@${ip} /home/me/dev/projects/prepare_repositories
		fi
	done

	stop_squid ${flags}
}

function prepare_seeder_cache {
	pushd /home/me/dev/projects/liferay-basic-training > /dev/null

	git clean -dfx -e dotfiles/seeder/cache

	dotfiles/seeder/restore.sh

	popd > /dev/null
}

function start_squid {
	if [[ ${@} == **--do-not-use-squid--** ]]
	then
		return
	fi

	echo ""
	echo "Starting Squid."
	echo ""

	for container_name in $(docker ps --all --format "{{.Names}}")
	do
		if [[ ${container_name} == liferay-dotfiles-seeder-squid-* ]] &&
		   [ ${container_name} != ${SQUID_CONTAINER_NAME} ]
		then
			echo "Deleting container ${container_name}."

			docker rm --force ${container_name} > /dev/null 2>&1
		fi
	done

	if ! docker container inspect ${SQUID_CONTAINER_NAME} > /dev/null 2>&1
	then
		echo "Creating container ${SQUID_CONTAINER_NAME}."

		docker run \
			--detach \
			--name ${SQUID_CONTAINER_NAME} \
			--env TZ=UTC \
			--publish 3128:3128 \
			--publish 3129:3129 \
			liferay/squid:5.0.54-20231121042952 > /dev/null 2>&1

		#
		# Wait for /tmp/seeder.crt to generate.
		#

		sleep 3
	fi

	while true
	do
		if [ "$(docker ps --filter name=${SQUID_CONTAINER_NAME} --quiet)" ]
		then
			echo "Container ${SQUID_CONTAINER_NAME} is up and running."

			break
		else
			echo "Starting container ${SQUID_CONTAINER_NAME}..."

			docker start ${SQUID_CONTAINER_NAME} > /dev/null 2>&1

			sleep 1
		fi
	done

	docker cp ${SQUID_CONTAINER_NAME}:/etc/squid/seeder.crt /tmp
}

function stop_squid {
	if [[ ${@} == **--do-not-use-squid--** ]]
	then
		return
	fi

	echo ""
	echo "Stopping Squid."

	docker stop ${SQUID_CONTAINER_NAME} > /dev/null 2>&1

	rm /tmp/seeder.crt
}

function sync_repository {
	echo "Syncing ${2}."

	local projects_dir="/home/me/dev/projects"

	if is_brian
	then
		projects_dir="/home/brian/dev/projects/github"
	fi

	if [ ! -e ${projects_dir}/${2} ]
	then
		echo ""
		echo "Repository does not exist at ${projects_dir}/${2}."

		exit
	fi

	rsync --archive --delete --exclude *.brian.* --exclude *.me.* --info=progress2 --rsh="ssh ${PUSH_ME_SSH_FLAGS}" ${projects_dir}/${2} me@${1}:/home/me/dev/projects

	write_git_config ${2}

	scp ${PUSH_ME_SSH_FLAGS} /tmp/liferay_basic_training_dotfiles_push_me_git_config me@${1}:/home/me/dev/projects/${2}/.git/config

	rm /tmp/liferay_basic_training_dotfiles_push_me_git_config
}

function write_git_config {
	if [ ${1} == "liferay-portal" ]
	then
		write_git_config_liferay_portal ${1}
	elif [ ${1} == "liferay-portal-ee" ]
	then
		write_git_config_liferay_portal_ee ${1}
	else
		write_git_config_default ${1}
	fi

	truncate -s -1 /tmp/liferay_basic_training_dotfiles_push_me_git_config
}

function write_git_config_default {
	cat <<EOF > /tmp/liferay_basic_training_dotfiles_push_me_git_config
[branch "master"]
	merge = refs/heads/master
	remote = origin
[remote "origin"]
	fetch = +refs/heads/*:refs/remotes/origin/*
	url = git@github.com:brianchandotcom/${1}.git
[remote "upstream"]
	fetch = +refs/heads/*:refs/remotes/upstream/*
	url = git@github.com:liferay/${1}.git
EOF
}

function write_git_config_liferay_portal {
	cat <<EOF > /tmp/liferay_basic_training_dotfiles_push_me_git_config
[branch "6.1.x"]
	merge = refs/heads/6.1.x
	remote = origin
[branch "6.2.x"]
	merge = refs/heads/6.2.x
	remote = origin
[branch "7.0.x"]
	merge = refs/heads/7.0.x
	remote = origin
[branch "7.1.x"]
	merge = refs/heads/7.1.x
	remote = origin
[branch "7.2.x"]
	merge = refs/heads/7.2.x
	remote = origin
[branch "7.3.x"]
	merge = refs/heads/7.3.x
	remote = origin
[branch "master"]
	merge = refs/heads/master
	remote = origin
[git-pull-request]
[remote "origin"]
	fetch = +refs/heads/*:refs/remotes/origin/*
	url = git@github.com:brianchandotcom/liferay-portal.git
[remote "upstream"]
	fetch = +refs/heads/*:refs/remotes/upstream/*
	url = git@github.com:liferay/liferay-portal.git
EOF
}

function write_git_config_liferay_portal_ee {
	cat <<EOF > /tmp/liferay_basic_training_dotfiles_push_me_git_config
[branch "6.1.x"]
	merge = refs/heads/6.1.x
	remote = origin
[branch "6.2.x"]
	merge = refs/heads/6.2.x
	remote = origin
[branch "7.0.x"]
	merge = refs/heads/7.0.x
	remote = origin
[branch "7.1.x"]
	merge = refs/heads/7.1.x
	remote = origin
[branch "7.2.x"]
	merge = refs/heads/7.2.x
	remote = origin
[branch "7.3.x"]
	merge = refs/heads/7.3.x
	remote = origin
[branch "ee-6.0.x"]
	merge = refs/heads/ee-6.0.x
	remote = origin
[branch "ee-6.1.30"]
	merge = refs/heads/ee-6.1.30
	remote = origin
[branch "ee-6.1.x"]
	merge = refs/heads/ee-6.1.x
	remote = origin
[branch "ee-6.2.10"]
	merge = refs/heads/ee-6.2.10
	remote = origin
[branch "ee-6.2.x"]
	merge = refs/heads/ee-6.2.x
	remote = origin
[branch "master"]
	merge = refs/heads/master
	remote = origin
[branch "master-private"]
	merge = refs/heads/master-private
	remote = origin
[git-pull-request "/home/me/dev/projects/liferay-portal-6.1.x"]
	update-branch = 6.1.x
[git-pull-request "/home/me/dev/projects/liferay-portal-6.2.x"]
	update-branch = 6.2.x
[git-pull-request "/home/me/dev/projects/liferay-portal-7.0.x"]
	update-branch = 7.0.x
[git-pull-request "/home/me/dev/projects/liferay-portal-7.1.x"]
	update-branch = 7.1.x
[git-pull-request "/home/me/dev/projects/liferay-portal-7.2.x"]
	update-branch = 7.2.x
[git-pull-request "/home/me/dev/projects/liferay-portal-7.3.x"]
	update-branch = 7.3.x
[git-pull-request "/home/me/dev/projects/liferay-portal-ee-6.0.x"]
	update-branch = ee-6.0.x
[git-pull-request "/home/me/dev/projects/liferay-portal-ee-6.1.30"]
	update-branch = ee-6.1.30
[git-pull-request "/home/me/dev/projects/liferay-portal-ee-6.1.x"]
	update-branch = ee-6.1.x
[git-pull-request "/home/me/dev/projects/liferay-portal-ee-6.2.10"]
	update-branch = ee-6.2.10
[git-pull-request "/home/me/dev/projects/liferay-portal-ee-6.2.x"]
	update-branch = ee-6.2.x
[git-pull-request "/home/me/dev/projects/liferay-portal-master-private"]
	update-branch = master-private
[remote "origin"]
	fetch = +refs/heads/*:refs/remotes/origin/*
	url = git@github.com:brianchandotcom/liferay-portal-ee.git
[remote "upstream"]
	fetch = +refs/heads/*:refs/remotes/upstream/*
	url = git@github.com:liferay/liferay-portal-ee.git
EOF
}

main "${@}"