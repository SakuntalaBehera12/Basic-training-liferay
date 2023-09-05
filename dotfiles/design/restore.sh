#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

function install_acrobat {

	#
	# https://www.reddit.com/r/Fedora/comments/wgmb3q/how_to_install_adobe_reader_in_fedora_36
	#

	dnf_install \
		atk.i686 \
		gdk-pixbuf2-xlib.i686 \
		gdk-pixbuf2.i686 \
		gtk2.i686 \
		libXt.i686 \
		mesa-libGL.i686 \
		mesa-libGLU.i686

	dnf_install libidn1.34

	rpm_install pangox-compat https://archives.fedoraproject.org/pub/archive/fedora/linux/releases/31/Everything/x86_64/os/Packages/p/pangox-compat-0.0.2-15.fc31.x86_64.rpm

	if ! rpm --query AdobeReader_enu &> /dev/null
	then
		download http://ftp.adobe.com/pub/adobe/reader/unix/9.x/9.5.5/enu/AdbeRdr9.5.5-1_i486linux_enu.rpm

		#
		# Use --nodeps to bypass the following error message even though
		# libidn1.34 and pangox-compat should provide the necessary libraries.
		#
		# error: Failed dependencies:
		#	libidn.so.11 is needed by AdobeReader_enu-9.5.5-1.i486
		#	libpangox-1.0.so.0 is needed by AdobeReader_enu-9.5.5-1.i486
		#

		rpm --install --nodeps ${SEEDER_CACHE_DIR}/AdbeRdr9.5.5-1_i486linux_enu.rpm
	fi
}

function install_figma {

	#
	# https://www.makeuseof.com/install-figma-linux
	#

	rpm_install figma-linux https://github.com/Figma-Linux/figma-linux/releases/download/v0.10.0/figma-linux_0.10.0_linux_x86_64.rpm
}

function main {
	install_acrobat
	#install_figma

	#
	# https://fosspost.org/survey-shows-60-of-vfx-designers-use-linux
	# https://www.reddit.com/r/linuxmemes/comments/hswvfk/as_a_graphic_designer_i_only_use_linux_yeah_you
	#

	dnf_install \
		gimp \
		pinta
		#inkscape \
		#openshot \
		#scribus \
		#shotcut

	#dnf_install kdenlive
}

main