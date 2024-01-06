#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

function main {
	local jmeter_version=5.6.2

	rm -fr /opt/apache-jmeter-${jmeter_version}

	download https://dlcdn.apache.org/jmeter/binaries/apache-jmeter-${jmeter_version}.tgz

	tar fxz ${SEEDER_CACHE_DIR}/apache-jmeter-${jmeter_version}.tgz -C /opt

	echo "[Desktop Entry]" > /usr/share/applications/jmeter.desktop
	echo "Exec=/opt/apache-jmeter-${jmeter_version}/bin/jmeter.sh" >> /usr/share/applications/jmeter.desktop
	echo "Icon=/opt/apache-jmeter-${jmeter_version}/bin/report-template/content/pages/icon-apache.png" >> /usr/share/applications/jmeter.desktop
	echo "Name=JMeter" >> /usr/share/applications/jmeter.desktop
	echo "Terminal=false" >> /usr/share/applications/jmeter.desktop
	echo "Type=Application" >> /usr/share/applications/jmeter.desktop
}

main