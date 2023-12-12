#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

dnf_install libreoffice

#
# https://askubuntu.com/questions/1260502/video-not-playing-in-libreoffice-impress
# https://gstreamer.freedesktop.org/documentation/installing/on-linux.html
#

dnf_install \
	gstreamer1-devel \
	gstreamer1-doc \
	gstreamer1-plugins-bad-free \
	gstreamer1-plugins-bad-free-devel \
	gstreamer1-plugins-bad-free-extras \
	gstreamer1-plugins-base-devel \
	gstreamer1-plugins-base-tools \
	gstreamer1-plugins-good \
	gstreamer1-plugins-good-extras \
	gstreamer1-plugins-ugly

#
# TODO Automate https://ask.libreoffice.org/t/is-it-possible-to-enter-the-presenter-console-in-impress-without-external-monitor/35828
#