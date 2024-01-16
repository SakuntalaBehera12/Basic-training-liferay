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
	else
		lc_log ERROR "Only builds are supported at this point."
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

function main {
	check_usage "${@}"

	shift 1

	command_${_COMMAND} "${@}"
}

main "${@}"