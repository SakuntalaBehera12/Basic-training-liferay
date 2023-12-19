#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

function customize_sysctl {
	echo "net.ipv4.tcp_fin_timeout=5" > /etc/sysctl.d/liferay-portal-benchmarks.conf
	echo "net.ipv4.tcp_syn_retries=50" >> /etc/sysctl.d/liferay-portal-benchmarks.conf
	echo "net.ipv4.tcp_syncookies=0" >> /etc/sysctl.d/liferay-portal-benchmarks.conf
	echo "net.ipv4.tcp_tw_recycle=1" >> /etc/sysctl.d/liferay-portal-benchmarks.conf
	echo "net.ipv4.tcp_tw_reuse=1" >> /etc/sysctl.d/liferay-portal-benchmarks.conf
	echo "net.ipv6.conf.all.disable_ipv6=1" >> /etc/sysctl.d/liferay-portal-benchmarks.conf
	echo "net.ipv6.conf.default.disable_ipv6=1" >> /etc/sysctl.d/liferay-portal-benchmarks.conf
	echo "vm.max_map_count=262144" >> /etc/sysctl.d/liferay-portal-benchmarks.conf
	echo "vm.swappiness=0" >> /etc/sysctl.d/liferay-portal-benchmarks.conf

	sysctl --system
}

function disable_services {

	#
	# Fedora 38 fails at disabling auditd. This is a nice to have.
	#

	#systemctl disable auditd.service --now

	systemctl disable crond.service --now
	systemctl disable lvm2-monitor.service --now
	systemctl disable rsyslog.service --now
	systemctl disable sysstat.service --now
}

function install_ifstat {

	#
	# Fedora installs https://man7.org/linux/man-pages/man8/ifstat.8.html
	#

	dnf_install ifstat

	#
	# We need https://linux.die.net/man/1/ifstat
	#

	ln -fs /usr/bin/ifstat /usr/bin/ifstat1
}

function install_jsch {
	download https://repo1.maven.org/maven2/com/jcraft/jsch/0.1.55/jsch-0.1.55.jar

	cp ${SEEDER_CACHE_DIR}/jsch-0.1.55.jar /opt/java/ant/lib/jsch-0.1.55.jar
}

function install_tomcat_apr {
	dnf_install expat-devel gcc

	#
	# JVM flags "-XX:+UseLargePages -XX:LargePageSizeInBytes=2m" requires the OS
	# to also set "vm.nr_hugepages"
	#

	echo "vm.nr_hugepages = 16384" >> /etc/sysctl.conf

	sysctl -p

	#
	# APR
	#

	local apr_version=1.7.4

	download https://dlcdn.apache.org/apr/apr-${apr_version}.tar.gz

	tar fxz ${SEEDER_CACHE_DIR}/apr-${apr_version}.tar.gz -C data --no-same-owner

	cd data/apr-${apr_version} || exit

	./configure --quiet

	make --quiet

	make install --quiet

	cd ../..

	rm -fr data/apr-${apr_version}

	#
	# APR util
	#

	local apr_util_version=1.6.3

	download https://dlcdn.apache.org/apr/apr-util-${apr_util_version}.tar.gz

	tar fxz ${SEEDER_CACHE_DIR}/apr-util-${apr_util_version}.tar.gz -C data --no-same-owner

	cd data/apr-util-${apr_util_version} || exit

	./configure --quiet --with-apr=/usr/local/apr

	make --quiet

	make install --quiet

	cd ../..

	rm -fr data/apr-util-${apr_util_version}

	#
	# Tomcat
	#

	local tomcat_native_version=1.2.39

	download https://dlcdn.apache.org/tomcat/tomcat-connectors/native/${tomcat_native_version}/source/tomcat-native-${tomcat_native_version}-src.tar.gz

	tar fxz ${SEEDER_CACHE_DIR}/tomcat-native-${tomcat_native_version}-src.tar.gz -C data --no-same-owner

	cd data/tomcat-native-${tomcat_native_version}-src/native || exit

	./configure --quiet --with-apr=/usr/local/apr --with-java-home=/opt/java/jdk

	make --quiet

	make install --quiet

	cd ../../..

	rm -fr data/tomcat-native-${tomcat_native_version}-src
}

function install_visualvm {
	rm -fr /opt/java/visualvm*

	#
	# Only 1.4.4 is supported
	#

	download https://github.com/oracle/visualvm/releases/download/1.4.4/visualvm_144.zip

	unzip -q ${SEEDER_CACHE_DIR}/visualvm_144.zip -d /opt/java
}

function install_x11vnc {
	dnf_install x11vnc

	chattr -i /home/me/.config/openbox/autostart.sh

	echo "x11vnc -bg -forever -noxdamage -noxrecord -passwd liferay -repeat -shared -skip_lockkeys -threads" >> /home/me/.config/openbox/autostart.sh

	chattr +i /home/me/.config/openbox/autostart.sh
}

function install_yourkit {
	rm -fr /opt/java/YourKit-JavaProfiler*
	rm -f /opt/java/yjp

	local yourkit_version=2023.5

	local yourkit_zip_version=${yourkit_version}-b231

	download https://archive.yourkit.com/yjp/${yourkit_version}/YourKit-JavaProfiler-${yourkit_zip_version}.zip

	unzip -q ${SEEDER_CACHE_DIR}/YourKit-JavaProfiler-${yourkit_zip_version}.zip -d /opt/java

	ln -fs /opt/java/YourKit-JavaProfiler-${yourkit_zip_version} /opt/java/yjp
}

function main {
	if [[ ${@} == **--liferay-portal-benchmarks--** ]]
	then
		customize_sysctl
		install_ifstat
		install_jsch
		install_visualvm
		install_x11vnc
		install_yourkit
	fi

	if [[ ${@} == **--liferay-portal-benchmarks-portal-server--** ]]
	then
		disable_services
		install_tomcat_apr
	fi
}

main ${@}