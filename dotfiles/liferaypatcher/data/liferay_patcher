#!/bin/bash

source /usr/local/patcher/_liferay_common.sh

function check_usage {
	_COMMAND=${1}

	if (! declare -f "command_${_COMMAND}" > /dev/null)
	then
		lc_log ERROR "Command does not exist."

		exit "${LIFERAY_COMMON_EXIT_CODE_BAD}"
	fi
}

function command_add {
	local type=${1}

	shift 1
	
	if [ "${type}" == "build" ]
	then
		command_add_build "${@}"
	elif [ "${type}" == "fix" ]
	then
		command_add_fix "${@}"
	else
		lc_log ERROR "Please specify build or fix after add."
	fi
}

function command_add_build {
	local version=${1}
	local hotfix=${2}

	if [ -z "${version}" ]
	then
		lc_log DEBUG "No parameters are set, opening regular build page."

		xdg-open "https://patcher.liferay.com/group/guest/patching/-/osb_patcher/builds/create"

		return
	fi

	if [ -z "${hotfix}" ]
	then
		lc_log ERROR "Please specify the hotfix to build on top."

		exit "${LIFERAY_COMMON_EXIT_CODE_BAD}"
	fi

	lc_log INFO "Downloading hotfix."

	lc_download "https://releases.liferay.com/dxp/hotfix/${version}/liferay-dxp-${version}-${hotfix}.zip" "/tmp/liferay-dxp-${version}-${hotfix}.zip"

	local build_id=$(unzip -p "/tmp/liferay-dxp-${version}-${hotfix}.zip" hotfix.json | jq -r '.build.id')

	rm -f "/tmp/liferay-dxp-${version}-${hotfix}.zip"

	xdg-open "https://patcher.liferay.com/group/guest/patching/-/osb_patcher/builds/create?_1_WAR_osbpatcherportlet_templatePatcherBuildId=${build_id}"
}

function command_add_fix {
	local fix_name=${1}

	if [ -z "${fix_name}" ]
	then
		lc_log ERROR "Please specify the list of issues fixed in this change, comma separated."

		exit "${LIFERAY_COMMON_EXIT_CODE_BAD}"
	fi

	if (git status --porcelain | grep .)
	then
		lc_log ERROR "Repository is dirty, please commit changes before adding a fix."

		exit "${LIFERAY_COMMON_EXIT_CODE_BAD}"
	fi

	local git_url=$(git remote get-url origin) 2>/dev/null

	if [[ "${git_url}" != "git@github.com:"*"liferay-portal-ee.git" ]]
	then
		lc_log ERROR "The origin remote is not set up properly, it should be set up using SSH."

		exit "${LIFERAY_COMMON_EXIT_CODE_BAD}"
	fi

	local local_branch=$(git rev-parse --abbrev-ref HEAD)

	local remote_branch="${fix_name}-$(date +%s)"

	lc_log INFO "Pushing to origin as ${remote_branch}."

	git push origin "${local_branch}:${remote_branch}"

	xdg-open "https://patcher.liferay.com/group/guest/patching/-/osb_patcher/fixes/create?_1_WAR_osbpatcherportlet_committish=${remote_branch}&_1_WAR_osbpatcherportlet_gitRemoteURL=${git_url}&_1_WAR_osbpatcherportlet_patcherFixName=${fix_name}"
}

function main {
	check_usage "${@}"

	shift 1

	command_${_COMMAND} "${@}"
}

main "${@}"