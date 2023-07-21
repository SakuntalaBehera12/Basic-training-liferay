#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

rm -fr /opt/apache-jmeter-5.6.2

download https://dlcdn.apache.org/jmeter/binaries/apache-jmeter-5.6.2.tgz

tar fxz data/apache-jmeter-5.6.2.tgz -C /opt

#rm data/apache-jmeter-5.6.2.tgz

echo "[Desktop Entry]" > /usr/share/applications/jmeter.desktop
echo "Exec=/opt/apache-jmeter-5.6.2/bin/jmeter.sh" >> /usr/share/applications/jmeter.desktop
echo "Icon=/opt/apache-jmeter-5.6.2/bin/report-template/content/pages/icon-apache.png" >> /usr/share/applications/jmeter.desktop
echo "Name=JMeter" >> /usr/share/applications/jmeter.desktop
echo "Terminal=false" >> /usr/share/applications/jmeter.desktop
echo "Type=Application" >> /usr/share/applications/jmeter.desktop