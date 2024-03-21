#!/bin/bash

#
# Bash script to monitor the laptop's built in battery
#
# Shows battery notifications when crossing the below thresholds,
#   in the direction indicated: ( + = rising, - = falling )
#
#   95% + (Battery Full.,       discreet notification sound)
#   20% - (Battery Low!,        notification "ding" sound)
#   10% - (Battery Very Low!!,  2 notification "ding" sounds)
#    5% - (Battery Critical!!!, error sound for 1 second)
#
# Location: /home/me/.liferay-device/me/.local/battery/battery-monitor.sh
#
# Running every minute as `me` user with cronjob `/etc/cron.d/battery-monitor`:
#SHELL=/bin/bash
#PATH=/sbin:/bin:/usr/sbin:/usr/bin
#MAILTO=root
#
## For details see man 4 crontabs
#
## Example of job definition:
## .---------------- minute (0 - 59)
## |  .------------- hour (0 - 23)
## |  |  .---------- day of month (1 - 31)
## |  |  |  .------- month (1 - 12) OR jan,feb,mar,apr ...
## |  |  |  |  .---- day of week (0 - 6) (Sunday=0 or 7) OR sun,mon,tue,wed,thu,fri,sat
## |  |  |  |  |
## *  *  *  *  * user-name  command to be executed
#
#  *  *  *  *  * me         /home/me/.liferay-device/me/.local/battery/battery-monitor.sh
#
# 
# Stores state for next run in files:
#  /home/me/.liferay-device/me/.local/battery/state
#  /home/me/.liferay-device/me/.local/battery/percent
#

function delete_state {
	# Delete last state files, if existing
	if [ -f /home/me/.liferay-device/me/.local/battery/state ]
	then
		rm /home/me/.liferay-device/me/.local/battery/state
	fi

	if [ -f /home/me/.liferay-device/me/.local/battery/percent ]
	then
		rm /home/me/.liferay-device/me/.local/battery/percent
	fi
}

function main {
  # If Openbox is not running with the `me` user, do nothing.
  # (this cronjon is also running with `me`)
	if [ $(ps ux | grep /usr/bin/openbox | grep -v grep | wc -l) -eq 0 ]
	then

		exit 1
	fi

	# Delete last state files older than 100 seconds.
	# Only test age of existing files.
	# This cronjob runs every minute, old files are leftover from shutdown or sleep.
	if [ -f /home/me/.liferay-device/me/.local/battery/state ]
	then
		if [ -f /home/me/.liferay-device/me/.local/battery/percent ]
		then
			# state 1, percent 1
			if [[ $(( $(date +%s) - $(stat -c %Y /home/me/.liferay-device/me/.local/battery/state) )) -gt 100 || \
     		$(( $(date +%s) - $(stat -c %Y /home/me/.liferay-device/me/.local/battery/percent) )) -gt 100 ]]
			then
				delete_state
			fi
		else
			# state 1, percent 0
			if [[ $(( $(date +%s) - $(stat -c %Y /home/me/.liferay-device/me/.local/battery/state) )) -gt 100 ]]
			then
				delete_state
			fi
		fi
	else
		if [ -f /home/me/.liferay-device/me/.local/battery/percent ]
		then
			# state 0 percent 1
			if [[ $(( $(date +%s) - $(stat -c %Y /home/me/.liferay-device/me/.local/battery/percent) )) -gt 100 ]]
			then
				delete_state
			fi
		fi
	fi	

	# Read battery state and level at the same time
	readarray -t battery_state_percent < <(upower -i /org/freedesktop/UPower/devices/battery_BAT0 | grep "  percentage:\|  state:")
	# Valid values: discharging, pending-charge, charging, fully-charged
	battery_state=$(echo "${battery_state_percent[0]}" | grep -o '[^ ]*$')
	# Integer value: 0 ... 100
	battery_percent=$(echo "${battery_state_percent[1]}" | grep -P -o '[0-9]+(?=%)')

	# Read previous state from files
	if [ -f /home/me/.liferay-device/me/.local/battery/state ]
	then
		last_state=$(</home/me/.liferay-device/me/.local/battery/state)
	fi

	if [ -f /home/me/.liferay-device/me/.local/battery/percent ]
	then
		last_percent=$(</home/me/.liferay-device/me/.local/battery/percent)
	fi

	# Just got larger than 94%
	if [[ "${battery_percent}" -ge 95 && ( ! -n "${last_percent}" || "${last_percent}" -lt 95 ) ]]
	then
		notify-send --expire-time=10000 "Battery Full." "${battery_percent}%  ${battery_state}"
		paplay /usr/share/sounds/freedesktop/stereo/dialog-information.oga
		write_state

		exit 0
	# Already larger than 94%
	elif [[ "${battery_percent}" -ge 95 && "${last_percent}" -ge 95 ]]
	then
		write_state

		exit 0
	fi

	# Just got below 6%
	if [[ "${battery_percent}" -le 5 && ( ! -n "${last_percent}" || "${last_percent}" -gt 5 ) ]]
	then
		notify-send --expire-time=10000 --urgency=CRITICAL "Battery Critical!!!" "${battery_percent}%  ${battery_state}"
		paplay /usr/share/sounds/freedesktop/stereo/suspend-error.oga
		write_state

		exit 0
	# Already below 6%
	elif [[ "${battery_percent}" -le 5 && "${last_percent}" -le 5 ]]
	then
		write_state

		exit 0
	fi

	# Just got below 11%
	if [[ "${battery_percent}" -le 10 && ( ! -n "${last_percent}" || "${last_percent}" -gt 10 ) ]]
	then
		notify-send --expire-time=10000 --urgency=CRITICAL "Battery Very Low!!" "${battery_percent}%  ${battery_state}"
		paplay /usr/share/sounds/freedesktop/stereo/dialog-warning.oga
		paplay /usr/share/sounds/freedesktop/stereo/dialog-warning.oga
		write_state

		exit 0
	# Already below 11%
	elif [[ "${battery_percent}" -le 10 && "${last_percent}" -le 10 ]]
	then
		write_state

		exit 0
	fi

	# Just got below 21%
	if [[ "${battery_percent}" -le 20 && ( ! -n "${last_percent}" || "${last_percent}" -gt 20 ) ]]
	then
		notify-send --expire-time=10000 "Battery Low!" "${battery_percent}%  ${battery_state}"
		paplay /usr/share/sounds/freedesktop/stereo/dialog-warning.oga
		write_state

		exit 0
	# Already below 21%
	elif [[ "${battery_percent}" -le 20 && "${last_percent}" -le 20 ]]
	then
		write_state

		exit 0
	fi

	# Between 21% and 94% (including 21 and 94)
	if [[ "${battery_percent}" -gt 20 && "${battery_percent}" -lt 95 ]]
	then
		write_state

		exit 0
	fi

	# Unexpected state, remove last state files and exit without saving
	delete_state

	exit 1
}

function write_state {
	# Save state to files for next run
	echo "${battery_state}" > /home/me/.liferay-device/me/.local/battery/state
	echo "${battery_percent}" > /home/me/.liferay-device/me/.local/battery/percent	
}

main
