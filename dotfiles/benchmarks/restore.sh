#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

function disable_services {
	systemctl disable auditd.service --now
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

function install_portal_server {

	#
	# JVM flags "-XX:+UseLargePages -XX:LargePageSizeInBytes=2m" requires the OS
	# to also set "vm.nr_hugepages"
	#

	echo "vm.nr_hugepages = 16384" >> /etc/sysctl.conf

	sysctl -p

	APR_UTIL_VERSION=1.6.3
	APR_VERSION=1.7.4
	TOMCAT_NATIVE_VERSION=1.2.39

	download https://dlcdn.apache.org/apr/apr-${APR_VERSION}.tar.gz
	download https://dlcdn.apache.org/apr/apr-util-${APR_UTIL_VERSION}.tar.gz
	download https://dlcdn.apache.org/tomcat/tomcat-connectors/native/${TOMCAT_NATIVE_VERSION}/source/tomcat-native-${TOMCAT_NATIVE_VERSION}-src.tar.gz

	dnf_install gcc expat-devel

	tar fxz ${SEEDER_CACHE_DIR}/apr-${APR_VERSION}.tar.gz -C data --no-same-owner
	cd data/apr-${APR_VERSION} || exit
	./configure --quiet
	make --quiet
	make install --quiet
	cd ../..

	tar fxz ${SEEDER_CACHE_DIR}/apr-util-${APR_UTIL_VERSION}.tar.gz -C data --no-same-owner
	cd data/apr-util-${APR_UTIL_VERSION} || exit
	./configure --quiet --with-apr=/usr/local/apr
	make --quiet
	make install --quiet
	cd ../..

	tar fxz ${SEEDER_CACHE_DIR}/tomcat-native-${TOMCAT_NATIVE_VERSION}-src.tar.gz -C data --no-same-owner
	cd data/tomcat-native-${TOMCAT_NATIVE_VERSION}-src/native || exit
	./configure --quiet --with-apr=/usr/local/apr --with-java-home=/opt/java/jdk
	make --quiet
	make install --quiet
	cd ../../..

	rm -fr data/apr-${APR_VERSION}
	rm -fr data/apr-util-${APR_UTIL_VERSION}
	rm -fr data/tomcat-native-${TOMCAT_NATIVE_VERSION}-src

	echo "export LD_LIBRARY_PATH=$LD_LIBRARY_PATH:/usr/local/apr/lib" >> /home/me/.bash_profile
}

function install_sysctl {
	cp data/sysctl.conf /etc/sysctl.d/benchmark.conf

	sysctl --system
}

function install_visualvm {
	rm -fr /opt/java/visualvm*

	# Currently only 1.4.4 is supported, so hardcode it

	download https://github.com/oracle/visualvm/releases/download/1.4.4/visualvm_144.zip

	unzip -q ${SEEDER_CACHE_DIR}/visualvm_144.zip -d /opt/java
}

function install_x11vnc {
	dnf_install x11vnc

	chattr -i /home/me/.config/openbox/autostart.sh

	echo "x11vnc -forever -bg -noxrecord -passwd liferay -shared -threads -noxdamage -skip_lockkeys -repeat" >> /home/me/.config/openbox/autostart.sh

	chattr +i /home/me/.config/openbox/autostart.sh
}

function install_yourkit {
	YOURKIT_VERSION=2023.5
	YOURKIT_ZIP_VERSION=${YOURKIT_VERSION}-b231

	rm -f /opt/java/yjp
	rm -fr /opt/java/YourKit-JavaProfiler*

	download https://archive.yourkit.com/yjp/${YOURKIT_VERSION}/YourKit-JavaProfiler-${YOURKIT_ZIP_VERSION}.zip

	unzip -q ${SEEDER_CACHE_DIR}/YourKit-JavaProfiler-${YOURKIT_ZIP_VERSION}.zip -d /opt/java

	ln -fs /opt/java/YourKit-JavaProfiler-${YOURKIT_ZIP_VERSION} /opt/java/yjp
}

#disable_services
install_ifstat
install_jsch
#install_portal_server
install_sysctl
install_visualvm
install_x11vnc
install_yourkit