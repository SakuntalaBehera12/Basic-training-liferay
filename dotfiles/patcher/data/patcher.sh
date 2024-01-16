#!/bin/bash

source /usr/local/patcher/_liferay_common.sh

function check_usage {
	_COMMAND=${1}

	shift 1
}

function command_add {
	local type=${1}
	
	if [ ${type} == "build" ]
	then
		command_add_build
	else
		lc_log ERROR "Only builds are supported at this point."
	fi
}

function main {
	check_usage "${@}"

	command_${_COMMAND} "${@}"
}

main "${@}"