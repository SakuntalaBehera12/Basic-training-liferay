#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

function install_ant {
	ANT_VERSION=1.9.16

	echo "Installing Ant ${ANT_VERSION}."

	rm -f /opt/java/ant
	rm -fr /opt/java/apache-ant-*

	download https://archive.apache.org/dist/ant/binaries/apache-ant-${ANT_VERSION}-bin.zip

	unzip -q ${SEEDER_CACHE_DIR}/apache-ant-${ANT_VERSION}-bin.zip -d /opt/java

	ln -fs /opt/java/apache-ant-${ANT_VERSION} /opt/java/ant

	download http://archive.eclipse.org/eclipse/downloads/drops/R-3.6-201006080911/ecj-3.6.jar

	cp ${SEEDER_CACHE_DIR}/ecj-3.6.jar /opt/java/ant/lib/ecj.jar
}

function install_java {
	install_java_x 6 zulu6.22.0.3-jdk6.0.119-linux_x64
	install_java_x 7 zulu7.56.0.11-ca-jdk7.0.352-linux_x64
	install_java_x 8 zulu8.74.0.17-ca-jdk8.0.392-linux_x64

	#
	# See 6b624cef49edabc9012d8dfb3cf74395a5bcc432
	#

	install_java_x 11 zulu11.52.13-ca-fx-jdk11.0.13-linux_x64
	#install_java_x 11 zulu11.68.17-ca-jdk11.0.21-linux_x64

	install_java_x 17 zulu17.46.19-ca-jdk17.0.9-linux_x64
	install_java_x 21 zulu21.30.15-ca-jdk21.0.1-linux_x64

	rm -f /opt/java/jdk

	ln -fs /opt/java/jdk8 /opt/java/jdk
}

function install_java_x {
	echo "Installing JDK ${1}."

	rm -f /opt/java/jdk${1}
	rm -fr /opt/java/zulu${1}.*

	if [ ${1} == "6" ]
	then
		dnf_install libnsl
	fi

	download https://cdn.azul.com/zulu/bin/${2}.tar.gz

	tar fxz ${SEEDER_CACHE_DIR}/${2}.tar.gz -C /opt/java

	ln -fs /opt/java/${2} /opt/java/jdk${1}
}

function install_maven {
	MAVEN_VERSION=3.9.6

	echo "Installing Maven ${MAVEN_VERSION}."

	rm -fr /opt/java/apache-maven-*
	rm -f /opt/java/maven

	download https://archive.apache.org/dist/maven/maven-3/${MAVEN_VERSION}/binaries/apache-maven-${MAVEN_VERSION}-bin.zip

	unzip -q ${SEEDER_CACHE_DIR}/apache-maven-${MAVEN_VERSION}-bin.zip -d /opt/java

	ln -fs /opt/java/apache-maven-${MAVEN_VERSION} /opt/java/maven
}

install_ant
install_java
install_maven