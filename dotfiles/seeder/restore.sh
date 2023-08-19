#!/bin/bash

set -e

cd $(dirname "${0}")

source ../_common.sh

function main {
	if [ ! -e cache.log ]
	then
		return
	fi

	declare -A file_names

	while read line
	do
		file_names[${line%%=*}]=1

		download "${line#*=}" ${line%%=*}
	done < cache.log

	find cache -type f -print0 |
	while IFS= read -r -d '' file_name
	do
		file_name=${file_name#*/}

		if [ ! -n "${file_names[${file_name}]}" ]
		then
			echo "Removing stale ${file_name}."

			rm cache/${file_name}
		fi
	done
}

main