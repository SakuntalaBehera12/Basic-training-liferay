#!/bin/bash

source /usr/local/patcher/_liferay_common.sh

function check_usage {
	_COMMAND=${1}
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
	fi


}

function main {
	check_usage "${@}"

	shift 1

	command_${_COMMAND} "${@}"
}

main "${@}"