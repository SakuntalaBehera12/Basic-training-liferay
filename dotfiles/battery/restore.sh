#!/bin/bash

cd $(dirname "${0}")

#source ../_common.sh

if [ -d /home/me/.liferay-device/me/.local/battery ]
then
	rm -rf /home/me/.liferay-device/me/.local/battery
fi

mkdir /home/me/.liferay-device/me/.local/battery
chown me:me /home/me/.liferay-device/me/.local/battery
	
cp data/battery-monitor.sh /home/me/.liferay-device/me/.local/battery/battery-monitor.sh
chown me:me /home/me/.liferay-device/me/.local/battery/battery-monitor.sh
chmod +x /home/me/.liferay-device/me/.local/battery/battery-monitor.sh

cp data/battery-monitor /etc/cron.d/battery-monitor
service crond restart
