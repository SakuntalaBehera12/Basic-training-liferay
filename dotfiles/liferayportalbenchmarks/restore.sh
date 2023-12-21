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

	#
	# Accept VisualVM license
	#

	local visualvm_conf_path=/home/me/.visualvm/1.4

	rm -fr ${visualvm_conf_path}

	mkdir --parent ${visualvm_conf_path}/var

	touch ${visualvm_conf_path}/var/license_accepted

	#
	# VisualGC plugin
	#

	download https://github.com/visualvm/visualvm.src/releases/download/1.4/com-sun-tools-visualvm-modules-visualgc.nbm

	mkdir --parent data/visualgc

	unzip -q ${SEEDER_CACHE_DIR}/com-sun-tools-visualvm-modules-visualgc.nbm -d data/visualgc

	/opt/java/jdk/bin/unpack200 --remove-pack-file data/visualgc/netbeans/modules/com-sun-tools-visualvm-modules-visualgc.jar.pack.gz data/visualgc/netbeans/modules/com-sun-tools-visualvm-modules-visualgc.jar
	/opt/java/jdk/bin/unpack200 --remove-pack-file data/visualgc/netbeans/modules/ext/jvmstat_graph.jar.pack.gz data/visualgc/netbeans/modules/ext/jvmstat_graph.jar
	/opt/java/jdk/bin/unpack200 --remove-pack-file data/visualgc/netbeans/modules/ext/jvmstat_util.jar.pack.gz data/visualgc/netbeans/modules/ext/jvmstat_util.jar
	/opt/java/jdk/bin/unpack200 --remove-pack-file data/visualgc/netbeans/modules/ext/visualgc.jar.pack.gz data/visualgc/netbeans/modules/ext/visualgc.jar

	cp -fr data/visualgc/netbeans/config ${visualvm_conf_path}
	cp -fr data/visualgc/netbeans/modules ${visualvm_conf_path}

	rm -fr data/visualgc

	#
	# VisualVM-Image-Capturer plugin
	#

	mkdir --parent data/visualvm-image-capturer

	unzip -q /home/me/dev/projects/liferay-benchmark-ee/visualvm-image-capturer/build/com-liferay-portal-benchmark.nbm -d data/visualvm-image-capturer

	/opt/java/jdk/bin/unpack200 --remove-pack-file data/visualvm-image-capturer/netbeans/modules/com-liferay-portal-benchmark.jar.pack.gz data/visualvm-image-capturer/netbeans/modules/com-liferay-portal-benchmark.jar

	cp -fr data/visualvm-image-capturer/netbeans/config ${visualvm_conf_path}
	cp -fr data/visualvm-image-capturer/netbeans/modules ${visualvm_conf_path}

	rm -fr data/visualvm-image-capturer

	mkdir --parent ${visualvm_conf_path}/config/Preferences/org/netbeans/modules/autoupdate

	echo "plugin_manager_accepted_license_ids=6786FEF5,AD9FBBC9" > ${visualvm_conf_path}/config/Preferences/org/netbeans/modules/autoupdate/ui.properties

	#
	# Remote connection
	#

	local hostname=192.168.150.10 # TODO: this host should be provided via commandline

	mkdir --parent ${visualvm_conf_path}/repository/hosts

	echo "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"no\"?>" > ${visualvm_conf_path}/repository/hosts/${hostname}.properties
	echo "<!DOCTYPE properties SYSTEM \"http://java.sun.com/dtd/properties.dtd\">" >> ${visualvm_conf_path}/repository/hosts/${hostname}.properties
	echo "<properties>" >> ${visualvm_conf_path}/repository/hosts/${hostname}.properties
	echo "<entry key=\"prop_preferred_position\">2147483646</entry>" >> ${visualvm_conf_path}/repository/hosts/${hostname}.properties
	echo "<entry key=\"snapshot_version\">1.0</entry>" >> ${visualvm_conf_path}/repository/hosts/${hostname}.properties
	echo "<entry key=\"prop_jstatd_refresh.0\">3.0</entry>" >> ${visualvm_conf_path}/repository/hosts/${hostname}.properties
	echo "<entry key=\"prop_jstatd_port.0\">2002</entry>" >> ${visualvm_conf_path}/repository/hosts/${hostname}.properties
	echo "<entry key=\"prop_hostname\">${hostname}</entry>" >> ${visualvm_conf_path}/repository/hosts/${hostname}.properties
	echo "<entry key=\"prop_name\">${hostname}</entry>" >> ${visualvm_conf_path}/repository/hosts/${hostname}.properties
	echo "<entry key=\"prop_relative_position\">0</entry>" >> ${visualvm_conf_path}/repository/hosts/${hostname}.properties
	echo "</properties>" >> ${visualvm_conf_path}/repository/hosts/${hostname}.properties

	chown --recursive me:me ${visualvm_conf_path}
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

	if [[ ${@} == **--liferay-portal-benchmarks-database-server--** ]]
	then
		set_up_mysql
	fi
}

function set_up_mysql {
	local mysql_conf_path=/home/me/mysql_conf

	local mysql_container_name=mysql_database

	run_as_me rm -rf ${mysql_conf_path}

	run_as_me mkdir ${mysql_conf_path}

	run_as_me docker rm -f ${mysql_container_name}

	run_as_me docker run --name ${mysql_container_name} -d -v ${mysql_conf_path}:/etc/mysql/conf.d -e MYSQL_ROOT_PASSWORD=liferay -p 3306:3306 mysql:8.0.35

	#
	# Wait a while for MySQL to fully startup. As soon as Docker starts the contianer, the port 3306 on the host system is listened, but the MySQL process in the container is still in its startup progress
	#

	sleep 15

	#
	# Conventional user for liferay-benchmark-ee to execute mysql commandline tools
	#

	run_as_me mysql -uroot -pliferay -e "create user 'me'@'%' identified by '';"
	run_as_me mysql -uroot -pliferay -e "alter user 'me'@'%' password expire never;"
	run_as_me mysql -uroot -pliferay -e "grant all privileges on *.* to 'me'@'%';"

	#
	# Conventional user for liferay-benchmark-ee/portal/presets/common/webapps/ROOT/WEB-INF/classes/portal-ext.properties
	#

	run_as_me mysql -uroot -pliferay -e "create user 'liferay'@'%' identified by 'liferay';"
	run_as_me mysql -uroot -pliferay -e "alter user 'liferay'@'%' password expire never;"
	run_as_me mysql -uroot -pliferay -e "grant all privileges on *.* to 'liferay'@'%';"

	#
	# MySQL configuration for benchmark
	#

	run_as_me echo "[mysqld]" > ${mysql_conf_path}/my.cnf
	run_as_me echo "bind-address = 0.0.0.0" >> ${mysql_conf_path}/my.cnf
	run_as_me echo "skip-external-locking" >> ${mysql_conf_path}/my.cnf
	run_as_me echo "back_log = 100" >> ${mysql_conf_path}/my.cnf
	run_as_me echo "max_connections = 1000" >> ${mysql_conf_path}/my.cnf
	run_as_me echo "table_open_cache = 2048" >> ${mysql_conf_path}/my.cnf
	run_as_me echo "max_allowed_packet = 1024M" >> ${mysql_conf_path}/my.cnf
	run_as_me echo "sort_buffer_size = 8M" >> ${mysql_conf_path}/my.cnf
	run_as_me echo "join_buffer_size = 8M" >> ${mysql_conf_path}/my.cnf
	run_as_me echo "thread_stack = 128K" >> ${mysql_conf_path}/my.cnf
	run_as_me echo "innodb_buffer_pool_size = 16G" >> ${mysql_conf_path}/my.cnf
	run_as_me echo "innodb_stats_persistent = 0" >> ${mysql_conf_path}/my.cnf
	run_as_me echo "explicit_defaults_for_timestamp=TRUE" >> ${mysql_conf_path}/my.cnf

	run_as_me docker restart ${mysql_container_name}
}

main ${@}