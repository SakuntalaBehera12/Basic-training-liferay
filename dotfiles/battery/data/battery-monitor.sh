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
	# Delete last state files if existing, using a single rm command
	rm -f /home/me/.liferay-device/me/.local/battery/{state,percent}
}

function main {

	# If Openbox is not running with the `me` user, do nothing.
	# (this cronjon is also running with `me`)
	if ! pgrep -u "$USER" -x openbox >/dev/null; then
		exit 1
	fi

	state_path="/home/me/.liferay-device/me/.local/battery/state"
	percent_path="/home/me/.liferay-device/me/.local/battery/percent"
	state_now=$(date +%s)
	# Contains the file age in seconds, if the file exists,
	# or $state_now - 120 (too old) if the file does not exist
	state_age=$(( state_now - $(stat -c %Y "$state_path" 2>/dev/null || echo $((state_now - 120)) ) ))
	percent_age=$(( state_now - $(stat -c %Y "$percent_path" 2>/dev/null || echo $((state_now - 120)) ) ))

	# If any of {state,percent} state files is older than 100 seconds, or nonexistent
	if [ $state_age -gt 100 ] || [ $percent_age -gt 100 ]; then
		delete_state
	fi

	# Read battery state and level at the same time
	readarray -t battery_state_percent < <(upower -i /org/freedesktop/UPower/devices/battery_BAT0 | grep "  percentage:\|  state:")
	# Valid values: discharging, pending-charge, charging, fully-charged
	battery_state=$(echo "${battery_state_percent[0]}" | grep -o '[^ ]*$')
	# Integer value: 0 ... 100
	battery_percent=$(echo "${battery_state_percent[1]}" | grep -P -o '[0-9]+(?=%)')

	# Validate battery percent
	if [[ "${battery_percent}" -lt 0 || "${battery_percent}" -gt 100 ]]; then
		delete_state
		exit 1
	fi

	# Read previous state from files
	[[ -f $state_path ]] && last_state=$(<"$state_path")
	[[ -f $percent_path ]] && last_percent=$(<"$percent_path")

	# Show battery percentage alerts, if needed
	if [[ "${battery_percent}" -le 5 ]]; then
		if [[ ! "${last_percent}" || "${last_percent}" -gt 5 ]]; then
		# Just got below 6%
			notify-send --expire-time=10000 --urgency=CRITICAL "Battery Critical!!!" "${battery_percent}%  ${battery_state}"
			paplay /usr/share/sounds/freedesktop/stereo/suspend-error.oga
		fi
	elif [[ "${battery_percent}" -le 10 ]]; then
		if [[ ! "${last_percent}" || "${last_percent}" -gt 10 ]]; then
		# Just got below 11%
			notify-send --expire-time=10000 --urgency=CRITICAL "Battery Very Low!!" "${battery_percent}%  ${battery_state}"
			paplay /usr/share/sounds/freedesktop/stereo/dialog-warning.oga
			paplay /usr/share/sounds/freedesktop/stereo/dialog-warning.oga
		fi
	elif [[ "${battery_percent}" -le 20 ]]; then
		if [[ ! "${last_percent}" || "${last_percent}" -gt 20 ]]; then
		# Just got below 21%
			notify-send --expire-time=10000 "Battery Low!" "${battery_percent}%  ${battery_state}"
			paplay /usr/share/sounds/freedesktop/stereo/dialog-warning.oga
		fi
	elif [[ "${battery_percent}" -ge 95 ]]; then
		if [[ ! "${last_percent}" || "${last_percent}" -lt 95 ]]; then
		# Just got larger than 94%
			notify-send --expire-time=10000 "Battery Full." "${battery_percent}%  ${battery_state}"
			paplay /usr/share/sounds/freedesktop/stereo/dialog-information.oga
		fi
	fi

	# Always save state to files for next run
	echo "${battery_state}" > "$state_path"
	echo "${battery_percent}" > "$percent_path"
}

main

