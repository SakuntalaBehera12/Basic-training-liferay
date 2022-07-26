#!/bin/bash

source ../_common.sh

function check_region {
	if [[ ! -z $SENTINELONE_SITE_REGION ]]
	then
		case $SENTINELONE_SITE_REGION in
			APAC)
				export SENTINELONE_SITE_TOKEN='eyJ1cmwiOiAiaHR0cHM6Ly9ldWNlMS0xMDUuc2VudGluZWxvbmUubmV0IiwgInNpdGVfa2V5IjogImZlNzIxNTRmMjUyZGJkZTUifQ==';;
			EU)
				export SENTINELONE_SITE_TOKEN='eyJ1cmwiOiAiaHR0cHM6Ly9ldWNlMS0xMDUuc2VudGluZWxvbmUubmV0IiwgInNpdGVfa2V5IjogIjJjMGZmYTIzMTVhZDVhNTAifQ==';;
			LATAM)
				export SENTINELONE_SITE_TOKEN='eyJ1cmwiOiAiaHR0cHM6Ly9ldWNlMS0xMDUuc2VudGluZWxvbmUubmV0IiwgInNpdGVfa2V5IjogImM3YzIyM2Q3NDUwMDY0YWYifQ==';;
			US)
				export SENTINELONE_SITE_TOKEN='eyJ1cmwiOiAiaHR0cHM6Ly9ldWNlMS0xMDUuc2VudGluZWxvbmUubmV0IiwgInNpdGVfa2V5IjogIjBjMmI4ZDhmZDIzZDBmZGEifQ==';;
			*)
				echo "Installation aborted. Your 'SENTINELONE_SITE_REGION' variable not set properly! Value: $SENTINELONE_SITE_REGION";;
		esac
	else
		echo "Installation aborted. Your 'SENTINELONE_SITE_REGION' variable not set!"
	fi
}

function main {
	if sentinelctl version >/dev/null 2>&1
	then
		SENTINEL_ALREADY_INSTALLED=1
	fi

	check_region
	rpm_install SentinelAgent https://storage.googleapis.com/lfr-sentinelone-installer/SentinelAgent_linux_v22_2_1_3.rpm
	site_token
	serial_number
}

function serial_number {
	# set the system serial number, so that InfoSec and IT can find out in case there is an alert in the dashboard which machine is it related to
	local serial_nunmber=$(dmidecode -s system-serial-number)

	if [[ -z $serial_nunmber ]]
	then
		echo "Unable to determine the serial number."

		return 1
	else
		sudo sentinelctl management customer_id set "$serial_nunmber"
	fi
}

function site_token {
	if [[ -n $SENTINEL_ALREADY_INSTALLED ]]
	then
		echo "Setting the site token when SentinelOne is already installed requires a passphrase. If you do not wish to change the site token, submit any passphrase."
	fi

	sudo sentinelctl management token set $SENTINELONE_SITE_TOKEN
}

main