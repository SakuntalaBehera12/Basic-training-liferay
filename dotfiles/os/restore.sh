#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

SCREEN_LOCK_TIMEOUT=15

function check_fedora_version {
	local supported_fedora_version="40"

	if [ $(rpm -E %fedora) != ${supported_fedora_version} ]
	then
		echo "The operating system is not Fedora ${supported_fedora_version}."

		exit 0
	fi
}

function customize_bash {
	me_restore_from_original /home/me/.bashrc

	run_as_me bash -c "cat /home/me/.bashrc data/.bashrc > /home/me/.bashrc.cat"

	run_as_me mv /home/me/.bashrc.cat /home/me/.bashrc
}

function customize_cryptsetup {
	local default_luks_device="$(lsblk -lo PATH,FSTYPE | grep crypto_LUKS | awk '{print $1}')"

	echo "ALL ALL=NOPASSWD: /sbin/cryptsetup" > /etc/sudoers.d/cryptsetup
}

function customize_cups {
	restore_from_original /etc/cups/cupsd.conf

	#
	# https://kernelmastery.com/enable-regular-users-to-add-printers-to-cups
	#

	sed -i "s/Require user @SYSTEM/Require user @SYSTEM me/g" /etc/cups/cupsd.conf

	systemctl restart cups.service

	#
	# http://localhost:631/admin
	#

}

function customize_dnf {
	restore_from_original /etc/dnf/dnf.conf

	echo "exclude=mysql-community-server" >> /etc/dnf/dnf.conf

	echo "#/bin/bash" > /usr/local/bin/dnf_upgrade
	echo "" >> /usr/local/bin/dnf_upgrade
	echo "rm -f /etc/yum.repos.d/skype-stable.repo" >> /usr/local/bin/dnf_upgrade
	echo "" >> /usr/local/bin/dnf_upgrade
	echo "/bin/dnf --assumeyes --nogpgcheck --refresh upgrade" >> /usr/local/bin/dnf_upgrade
	echo "" >> /usr/local/bin/dnf_upgrade
	echo "#" >> /usr/local/bin/dnf_upgrade
	echo "# To run this script, type: sudo dnf_upgrade" >> /usr/local/bin/dnf_upgrade
	echo "#" >> /usr/local/bin/dnf_upgrade

	chmod u+x /usr/local/bin/dnf_upgrade

	echo "me ALL= /usr/local/bin/dnf_upgrade" > /etc/sudoers.d/dnf_upgrade
}

function customize_git {
	if [ ! -e /home/me/.gitconfig ]
	then
		run_as_me cp data/.gitconfig /home/me
	fi

	if [ ! -e /usr/local/bin/git-new-workdir ]
	then
		download https://raw.githubusercontent.com/git/git/v2.41.0/contrib/workdir/git-new-workdir git-new-workdir-2.41.0

		cp ${SEEDER_CACHE_DIR}/git-new-workdir-2.41.0 /usr/local/bin/git-new-workdir

		chmod a+x /usr/local/bin/git-new-workdir
	fi

	run_as_me cp data/gc_repositories /home/me/dev/projects
	run_as_me cp data/prepare_repositories /home/me/dev/projects
	run_as_me cp data/update_repositories /home/me/dev/projects

	dnf_add_repo https://cli.github.com/packages/rpm/gh-cli.repo

	dnf_install gh
}

function customize_hostname {
	local custom_hostname=$(get_flag_value os-hostname ${@})

	if [ -z ${custom_hostname} ]
	then
		custom_hostname="liferay-$(random_letter)$(random_digit)$(random_letter)$(random_digit)$(random_letter)$(random_digit)$(random_letter)$(random_digit)"
	fi

	if [ $(hostname) == "fedora" ] ||
	   [ $(hostname) == "localhost.localdomain" ]
	then
		hostnamectl set-hostname ${custom_hostname}
	fi
}

function customize_hosts {
	restore_from_original /etc/hosts

	for i in {1..9}
	do
		echo "127.0.0.1 test-virtual-host-${i}.com" >> /etc/hosts
	done

	echo "#" >> /etc/hosts
	echo "# Edit this file with the command: sudoedit /etc/hosts" >> /etc/hosts
	echo "#" >> /etc/hosts

	echo "me ALL= sudoedit /etc/hosts" > /etc/sudoers.d/edit_etc_hosts
}

function customize_liferay_device {
	run_as_me mkdir -p /home/me/.liferay-device/me

	if [ -e /home/me/.liferay-device.json ]
	then
		mv /home/me/.liferay-device.json /home/me/.liferay-device/config.json
	fi

	if [ ! -e /home/me/.liferay-device/config.json ]
	then
		run_as_me cp data/.liferay-device/config.json /home/me/.liferay-device
	fi

	cp data/check_liferay_device /usr/local/bin
}

function customize_limits {
	restore_from_original /etc/security/limits.conf

	echo "me hard nofile 100000" >> /etc/security/limits.conf
	echo "me soft nofile 100000" >> /etc/security/limits.conf
}

function customize_login {
	restore_from_original /etc/lxdm/PreLogin

	restore_from_original /etc/lxdm/PostLogin

	echo "/bin/bash -c \"/usr/libexec/notification-daemon &\"" >> /etc/lxdm/PostLogin
	echo "" >> /etc/lxdm/PostLogin
	echo "/bin/bash -c \"/usr/bin/sudo /usr/local/bin/xrandr_monitor\"" >> /etc/lxdm/PostLogin

	if [[ ${@} != **--skip-check-liferay-device--** ]]
	then
		echo "/bin/bash /usr/local/bin/check_liferay_device" >> /etc/lxdm/PostLogin
	fi

	echo "/bin/bash /usr/local/bin/xinput_logitech_mouse" >> /etc/lxdm/PostLogin
	echo "/bin/bash /usr/local/bin/xinput_touchpad" >> /etc/lxdm/PostLogin
	echo "/bin/bash /usr/local/bin/xset_screensaver" >> /etc/lxdm/PostLogin
	echo "/bin/bash -c \"(sleep 120 ; /usr/bin/sudo /usr/local/bin/update_time_zone) &\"" >> /etc/lxdm/PostLogin
}

function customize_lxdm {

	#
	# http://allanmcrae.com/2011/08/simple-arch-linux-theme-for-lxdm/
	#

	#download http://allanmcrae.com/files/lxdm-theme.tar.gz

	#mkdir /usr/share/lxdm/themes/simple

	#tar fxz ${SEEDER_CACHE_DIR}/lxdm-theme.tar.gz -C /usr/share/lxdm/themes/simple

	restore_from_original /etc/lxdm/lxdm.conf

	sed -i "s@# session=/usr/bin/startlxde@session=/usr/bin/openbox-session@" /etc/lxdm/lxdm.conf
	sed -i "s@.*autologin=.*@autologin=me@" /etc/lxdm/lxdm.conf
	sed -i "s@bottom_pane=1@bottom_pane=0@" /etc/lxdm/lxdm.conf
	sed -i "s@disable=0@disable=1@" /etc/lxdm/lxdm.conf
	sed -i "s@gtk_theme=Clearlooks@gtk_theme=Adwaita-dark@" /etc/lxdm/lxdm.conf
	sed -i "s@lang=1@lang=0@" /etc/lxdm/lxdm.conf
	#sed -i "s@theme=Industrial@theme=simple@" /etc/lxdm/lxdm.conf

	restore_from_original /usr/share/backgrounds/default.png

	#
	# https://upload.wikimedia.org/wikipedia/commons/7/71/Black.png
	#

	#cp data/black.png /usr/share/backgrounds/default.png
}

function customize_notifications {

	#
	# https://bbs.archlinux.org/viewtopic.php?id=133618
	# https://wiki.archlinux.org/title/Desktop_notifications
	#

	#echo "[D-BUS Service]" > /usr/share/dbus-1/services/org.freedesktop.Notifications.service
	#echo "Exec=/usr/libexec/notification-daemon" >> /usr/share/dbus-1/services/org.freedesktop.Notifications.service
	#echo "Name=org.freedesktop.Notifications" >> /usr/share/dbus-1/services/org.freedesktop.Notifications.service

	if [ -e /usr/share/dbus-1/services/org.freedesktop.Notifications.service ]
	then
		rm /usr/share/dbus-1/services/org.freedesktop.Notifications.service
	fi

	if [ -e /usr/libexec/notification-daemon.original ]
	then
		echo "Notification daemon is already patched."

		return
	fi

	echo "Patching notification daemon."

	restore_from_original /usr/libexec/notification-daemon

	rm -fr data/notification-daemon-3.20.0

	download https://gitlab.gnome.org/Archive/notification-daemon/-/archive/3.20.0/notification-daemon-3.20.0.tar.gz

	tar fxz ${SEEDER_CACHE_DIR}/notification-daemon-3.20.0.tar.gz -C data

	#
	# https://github.com/gnome-pomodoro/gnome-pomodoro/issues/325
	#

	dnf_install autoconf autoconf-archive automake gettext-devel gtk3-devel libtool

	#
	# https://gitlab.gnome.org/GNOME/geocode-glib/-/commit/6ba0e38fd1987be0de8432afd93b9a5c1f487b63
	#
	# rpm -q gettext
	#

	sed -i "s/AM_GNU_GETTEXT_VERSION(\[0.19.4\])/AM_GNU_GETTEXT_VERSION(\[0.21.1\])/" data/notification-daemon-3.20.0/configure.ac

	#
	# https://jacekkowalczyk.wordpress.com/2013/06/12/how-to-workaround-a-bug-exceeded-maximum-number-of-notifications-on-linux
	# https://lists.freedesktop.org/archives/galago-devel/2011-September/000116.html
	#

	sed -i "s/#define MAX_NOTIFICATIONS 20/#define MAX_NOTIFICATIONS 100000/" data/notification-daemon-3.20.0/src/nd-daemon.c

	pushd data/notification-daemon-3.20.0 > /dev/null

	./autogen.sh > notification-daemon.autogen.log 2>&1

	make > notification-daemon.make.log 2>&1

	mv notification-daemon.*.log ../..

	popd > /dev/null

	if [ -e data/notification-daemon-3.20.0/src/notification-daemon ]
	then
		echo "Successfully patched notification daemon."

		killall notification-daemon > /dev/null 2>&1

		cp data/notification-daemon-3.20.0/src/notification-daemon /usr/libexec/notification-daemon
	else
		echo "Failed to patch notification daemon."
	fi

	rm -fr data/notification-daemon-3.20.0
}

function customize_nsswitch {
	restore_from_original /etc/nsswitch.conf

	echo "#" >> /etc/nsswitch.conf
	echo "# Edit this file with the command: sudoedit /etc/nsswitch.conf" >> /etc/nsswitch.conf
	echo "#" >> /etc/nsswitch.conf

	echo "me ALL= sudoedit /etc/nsswitch.conf" > /etc/sudoers.d/edit_etc_nsswitch
}

function customize_nvidia {

	#
	# Disable the Nouveau driver on laptops with Nvidia video cards. During
	# the first reboot after installing Fedora, go to the boot loader menu,
	# select the kernel, and press the "e" key. Find the line with "rhgh quiet"
	# and append it with "rd.driver.blacklist=nouveau".
	#
	# The following commands permanently disables the Nouveau driver on every
	# bootup.
	#

	#lsmod | grep nvidia > /dev/null || return

	if [ ! -e /etc/modprobe.d/nouveau-blacklist.conf ]
	then
		echo "blacklist nouveau" > /etc/modprobe.d/nouveau-blacklist.conf

		restore_from_original /etc/default/grub

		sed -i "s/rhgb quiet/rhgb quiet rd.driver.blacklist=nouveau/" /etc/default/grub

		grub2-mkconfig -o /boot/grub2/grub.cfg
	fi

	#
	# https://community.frame.work/t/responded-kernel-wont-boot-6-7-3-200-fedora-workstation-39-intel-12th-gen/45027/8
	#

	#
	# https://rpmfusion.org/Howto/NVIDIA
	#

	#dnf_install akmod-nvidia

	#
	# https://invariance.dev/2021-04-13-repair-windows-efi-partition-after-dual-boot-installation.html
	#

	#
	# Repair Computer > Troubleshoot > Advanced > Command Prompt
	#
	# diskpart
	# diskpart> list disk
	# diskpart> sel disk 0
	# diskpart> list vol
	# diskpart> sel vol 0 // EFI volume
	# diskpart> assign letter=F
	# diskpart> exit
	# bcdboot C:\Windows /s F: /f ALL
}

function customize_openbox {

	#
	# Autostart
	#

	run_as_me mkdir -p /home/me/.config/openbox

	chattr -i /home/me/.config/openbox

	if [ -e /home/me/.config/openbox/autostart.sh ]
	then
		chattr -i /home/me/.config/openbox/autostart.sh
	fi

	echo "#!/bin/bash" > /home/me/.config/openbox/autostart.sh
	echo "" >> /home/me/.config/openbox/autostart.sh
	echo "/usr/libexec/polkit-gnome-authentication-agent-1 &" >> /home/me/.config/openbox/autostart.sh
	echo "/usr/local/bin/conky_nanny start" >> /home/me/.config/openbox/autostart.sh
	echo "xautolock -time ${SCREEN_LOCK_TIMEOUT} -locker xsecurelock &" >> /home/me/.config/openbox/autostart.sh
	echo "xfce4-volumed-pulse" >> /home/me/.config/openbox/autostart.sh
	echo "xsetroot -solid black" >> /home/me/.config/openbox/autostart.sh

	chmod a+x /home/me/.config/openbox/autostart.sh

	chattr +i /home/me/.config/openbox/autostart.sh

	#
	# Desktops
	#

	if [ -e /home/me/.config/openbox/rc.xml ]
	then
		chattr -i /home/me/.config/openbox/rc.xml
	fi

	cp -f /etc/xdg/openbox/rc.xml /home/me/.config/openbox/rc.xml

	sed -i "s@manageDesktops>yes</manageDesktops@manageDesktops>no</manageDesktops@" /home/me/.config/openbox/rc.xml
	sed -i "s@number>4</number@number>3</number@" /home/me/.config/openbox/rc.xml

	#
	# Key Bindings
	#

	#
	# https://ubuntu-mate.community/t/error-cannot-autolaunch-d-bus-without-x11-display/11928
	#

	dbus-launch gsettings set org.gnome.desktop.wm.keybindings activate-window-menu "[]"

	run_as_me dbus-launch gsettings set org.gnome.desktop.wm.keybindings activate-window-menu "[]"

	perl -0777 -pi -e 's@<keybind key="A-space">(\n *<[^/].*)*\n *</keybind>@<!--$&-->@' /home/me/.config/openbox/rc.xml

	sed -i "s/A-Tab/W-Tab/" /home/me/.config/openbox/rc.xml
	sed -i "s/A-S-Tab/W-S-Tab/" /home/me/.config/openbox/rc.xml
	sed -i "s/W-F1/W-1/" /home/me/.config/openbox/rc.xml
	sed -i "s/W-F2/W-2/" /home/me/.config/openbox/rc.xml
	sed -i "s/W-F3/W-3/" /home/me/.config/openbox/rc.xml

	local openboxRCKeyBindings=$(cat data/openbox_rc_key_bindings.xml | tr '\n' ';' | sed 's/;/\\n/g')

	sed -i "s@</keyboard>@${openboxRCKeyBindings}\n</keyboard>@" /home/me/.config/openbox/rc.xml

	rm -fr /etc/sudoers.d/brightness_update
	rm -fr /usr/local/bin/brightness_update

	cp data/update_brightness /usr/local/bin

	echo "ALL ALL=NOPASSWD: /usr/local/bin/update_brightness" > /etc/sudoers.d/update_brightness

	#
	# Fonts
	#

	#sed -i "s/sans/Lucida Grande Medium/g" /home/me/.config/openbox/rc.xml

	#
	# Icons - Logout
	#

	#
	# https://www.onlinewebfonts.com/icon/115458
	#

	echo "[Desktop Entry]" > /usr/share/applications/logout.desktop
	echo "Exec=openbox --exit" >> /usr/share/applications/logout.desktop
	echo "Icon=/usr/share/applications/logout.png" >> /usr/share/applications/logout.desktop
	echo "Name=Logout" >> /usr/share/applications/logout.desktop
	echo "Terminal=false" >> /usr/share/applications/logout.desktop
	echo "Type=Application" >> /usr/share/applications/logout.desktop

	cp data/logout.png /usr/share/applications

	#
	# Icons - Reboot
	#

	echo "[Desktop Entry]" > /usr/share/applications/reboot.desktop
	echo "Exec=reboot" >> /usr/share/applications/reboot.desktop
	echo "Icon=/usr/share/applications/reboot.png" >> /usr/share/applications/reboot.desktop
	echo "Name=Reboot" >> /usr/share/applications/reboot.desktop
	echo "Terminal=false" >> /usr/share/applications/reboot.desktop
	echo "Type=Application" >> /usr/share/applications/reboot.desktop

	cp data/reboot.png /usr/share/applications

	#
	# Icons - Shutdown
	#

	echo "[Desktop Entry]" > /usr/share/applications/shutdown.desktop
	echo "Exec=systemctl poweroff -i" >> /usr/share/applications/shutdown.desktop
	echo "Icon=/usr/share/applications/shutdown.png" >> /usr/share/applications/shutdown.desktop
	echo "Name=Shutdown" >> /usr/share/applications/shutdown.desktop
	echo "Terminal=false" >> /usr/share/applications/shutdown.desktop
	echo "Type=Application" >> /usr/share/applications/shutdown.desktop

	cp data/shutdown.png /usr/share/applications

	#
	# Mouse
	#

	#
	# https://forum.slitaz.org/topic/disable-openbox-menu
	#

	sed -i "s@<action name=\"ShowMenu\"><menu>client-list-combined-menu</menu></action>@@" /home/me/.config/openbox/rc.xml
	sed -i "s@<action name=\"ShowMenu\"><menu>root-menu</menu></action>@@" /home/me/.config/openbox/rc.xml

	#
	# Window Decorations
	#

	local openboxRCWindowDecorations=$(cat data/openbox_rc_window_decorations.xml | tr '\n' ';' | sed 's/;/\\n/g')

	sed -i "s@</openbox_config>@${openboxRCWindowDecorations}\n</openbox_config>@" /home/me/.config/openbox/rc.xml

	chattr +i /home/me/.config/openbox/rc.xml

	chattr +i /home/me/.config/openbox

	#
	# Disable LXPanel
	#

	chmod g-x /bin/lxpanel
	chmod o-x /bin/lxpanel

	chmod g-x /bin/lxpanelctl
	chmod o-x /bin/lxpanelctl
}

function customize_pwquality {
	restore_from_original /etc/security/pwquality.conf

	echo "lcredit=-1" >> /etc/security/pwquality.conf
	echo "minlen=10" >> /etc/security/pwquality.conf
	echo "ucredit=-1" >> /etc/security/pwquality.conf
}

function customize_screensaver {

	#
	# https://ubuntuforums.org/showthread.php?t=1283057
	# http://www.shallowsky.com/linux/x-screen-blanking.html
	#

	echo "xset -dpms" > xset_screensaver
	echo "xset s $((60 * (SCREEN_LOCK_TIMEOUT - 1)))" >> xset_screensaver

	chmod a+x xset_screensaver

	#./xset_screensaver

	mv xset_screensaver /usr/local/bin
}

function customize_shutdown {
	echo "ALL ALL=NOPASSWD: /sbin/shutdown" > /etc/sudoers.d/shutdown
}

function customize_ssh {
	systemctl enable sshd.service

	systemctl start sshd.service

	run_as_me mkdir -p /home/me/.ssh

	chmod 700 /home/me/.ssh

	run_as_me echo "Host *" > /home/me/.ssh/config
	run_as_me echo -e "\tIdentityAgent /home/me/.1password/agent.sock" >> /home/me/.ssh/config

	chmod 600 /home/me/.ssh/config

	chown me:me /home/me/.ssh/config
}

function customize_sysctl {
	restore_from_original /etc/sysctl.conf

	echo "fs.inotify.max_user_watches=524288" >> /etc/sysctl.conf
}

function customize_systemd_udev_settle {

	#
	# https://bodhi.fedoraproject.org/updates/FEDORA-2020-2faf839786
	# https://bugzilla.redhat.com/show_bug.cgi?id=1854099
	# https://bugzilla.redhat.com/show_bug.cgi?id=1971148
	# https://www.reddit.com/r/Ubuntu/comments/ilf0zg/slow_booting_systemdudevsettleservice
	#

	systemctl mask systemd-udev-settle
}

function customize_time_zone {

	#
	# https://linuxize.com/post/how-to-set-or-change-timezone-in-linux
	#

	echo "me ALL= /bin/timedatectl" > /etc/sudoers.d/timedatectl

	chmod 775 data/update_time_zone

	cp data/update_time_zone /usr/local/bin

	echo "ALL ALL=NOPASSWD: /usr/local/bin/update_time_zone" > /etc/sudoers.d/update_time_zone

	#
	# https://access.redhat.com/solutions/3034801
	#

	timedatectl set-local-rtc 0
}

function customize_vi {
	restore_from_original /etc/virc

	echo "set nofixeol" >> /etc/virc
	echo "set tabstop=4" >> /etc/virc
}

function customize_wifi {

	#
	# https://discussion.fedoraproject.org/t/tip-lower-wifi-latency-by-disabling-wifi-power-management
	# https://gist.github.com/jcberthon/ea8cfe278998968ba7c5a95344bc8b55
	# https://linustechtips.com/topic/1428381-kubuntu-keep-log-me-off-my-wifi
	#

	echo "[connection]" > /etc/NetworkManager/conf.d/wifi-powersave-off.conf
	echo "wifi.powersave=2" >> /etc/NetworkManager/conf.d/wifi-powersave-off.conf
}

function customize_xdg_settings {
	#echo "ALL ALL=NOPASSWD: /bin/xdg-settings" > /etc/sudoers.d/xdg-settings

	rm -f /etc/sudoers.d/xdg-settings

	#
	# https://unix.stackexchange.com/questions/77136/xdg-open-default-applications-behavior
	#
	# xdg-mime query filetype foo.pdf
	#

	run_as_me mkdir -p /home/me/.local/share/applications

	run_as_me cp data/mimeapps.list /home/me/.local/share/applications/mimeapps.list
}

function customize_xinput {
	dnf_install solaar

	chmod 775 data/xinput_logitech_mouse

	cp data/xinput_logitech_mouse /usr/local/bin

	chmod 775 data/xinput_touchpad

	cp data/xinput_touchpad /usr/local/bin

	#if [ -n "$(DISPLAY=:0.0 xinput --list | grep Chicony)" ]
	#then
		localectl set-keymap us
		localectl set-x11-keymap us
	#else
	#	localectl set-keymap us
	#	localectl --no-convert set-x11-keymap br
	#fi

	echo "me ALL= /bin/localectl" > /etc/sudoers.d/localectl
}

function customize_xrandr {

	#
	# lxrandr
	#

	chmod g-x /bin/lxrandr
	chmod o-x /bin/lxrandr

	chmod 744 data/lxrandr_wrapper

	cp data/lxrandr_wrapper /usr/local/bin

	if [[ ${@} == **--unlimited-xrandr--** ]]
	then
		sed -i "s/local usage_max=100/local usage_max=999999/" /usr/local/bin/lxrandr_wrapper
	fi

	echo "ALL ALL=NOPASSWD: /usr/local/bin/lxrandr_wrapper" > /etc/sudoers.d/lxrandr_wrapper

	rm -fr /usr/share/applications/lxrandr.desktop

	#
	# xrandr
	#

	chmod g-x /bin/xrandr
	chmod o-x /bin/xrandr

	chmod 744 data/xrandr_wrapper

	cp data/xrandr_wrapper /usr/local/bin

	if [[ ${@} == **--unlimited-xrandr--** ]]
	then
		sed -i "s/local usage_max=100/local usage_max=999999/" /usr/local/bin/xrandr_wrapper
	fi

	echo "ALL ALL=NOPASSWD: /usr/local/bin/xrandr_wrapper" > /etc/sudoers.d/xrandr_wrapper

	#
	# xrandr_monitor
	#

	chmod 775 data/xrandr_monitor

	cp data/xrandr_monitor /usr/local/bin

	echo "ALL ALL=NOPASSWD: /usr/local/bin/xrandr_monitor" > /etc/sudoers.d/xrandr_monitor

	rm -f /etc/udev/rules.d/*xrandrmonitor*.rules

	echo "ACTION==\"change\", RUN+=\"/bin/sudo /usr/local/bin/xrandr_monitor\", SUBSYSTEM==\"drm\"" > /etc/udev/rules.d/99-xrandrmonitor.rules

	udevadm control --reload
}

function disable_firewall {

	#
	# https://serverfault.com/questions/429991/how-to-solve-nt-status-host-unreachable-in-centos-when-connecting-to-windows-f
	#

	systemctl disable firewalld --now
}

function disable_selinux {

	#
	# https://serverfault.com/questions/579720/smbclient-directory-listing-gives-nt-status-access-denied/834160#834160
	# https://unix.stackexchange.com/questions/439712/samba-share-between-fedora-machines
	# https://www.cyberciti.biz/faq/disable-selinux-on-centos-7-rhel-7-fedora-linux
	#

	restore_from_original /etc/selinux/config

	sed -i "s/SELINUX=enforcing/SELINUX=disabled/" /etc/selinux/config
	sed -i "s/SELINUX=permissive/SELINUX=disabled/" /etc/selinux/config
}

function install_autokey {
	dnf_install autokey-gtk gtksourceview3

	rm -fr /home/me/.config/autokey

	run_as_me mkdir -p /home/me/.config/autokey

	cp -R data/autokey /home/me/.config

	mkdir -p /home/me/.config/autostart

	chattr -i /home/me/.config/autostart

	mv /home/me/.config/autokey/autokey.desktop /home/me/.config/autostart

	chattr +i /home/me/.config/autostart

	cp data/start_minimized.py /usr/local/bin

	#
	# https://askubuntu.com/questions/269574/wmctrl-focus-most-recent-window-of-an-app
	#

	cp data/wmctrl_focus_on_app /usr/local/bin
}

function install_battery_notification {
	chmod 775 data/battery_notification

	cp data/battery_notification /usr/local/bin

	echo "MAILTO=root" > /etc/cron.d/battery_notification
	echo "PATH=/sbin:/bin:/usr/sbin:/usr/bin" >> /etc/cron.d/battery_notification
	echo "SHELL=/bin/bash" >> /etc/cron.d/battery_notification
	echo "  *  *  *  *  * me /usr/local/bin/battery_notification" >> /etc/cron.d/battery_notification

	service crond restart
}

function install_bluetooth {

	#
	# https://www.maketecheasier.com/setup-bluetooth-in-linux
	#

	dnf_install blueman

	systemctl enable bluetooth.service

	systemctl start bluetooth.service
}

function install_chrony {
	dnf_install chrony

	systemctl enable chronyd.service

	systemctl start chronyd.service
}

function install_conky {
	dnf_install conky

	rm -f /usr/share/applications/conky.desktop

	cp data/conky_nanny /usr/local/bin

	chmod u+x /usr/local/bin/conky_nanny

	#
	# https://askubuntu.com/questions/181663/how-to-get-conky-to-stay-on-the-desktop
	# https://bbs.archlinux.org/viewtopic.php?id=198630
	# https://unix.stackexchange.com/questions/43347/whats-the-right-way-to-display-system-sound-volume-in-conky
	# https://unix.stackexchange.com/questions/89571/how-to-get-volume-level-from-the-command-line
	#

	if [ -e /home/me/.conky.lua ]
	then
		chattr -i /home/me/.conky.lua
	fi

	cp data/.conky.lua /home/me

	chattr +i /home/me/.conky.lua

	if [ -e /home/me/.conkyrc ]
	then
		chattr -i /home/me/.conkyrc
	fi

	cp data/.conkyrc /home/me

	chattr +i /home/me/.conkyrc

	if [ -e /home/me/.conkyrc.original ]
	then
		chattr -i /home/me/.conkyrc.original
	fi

	cp data/.conkyrc /home/me/.conkyrc.original

	chattr +i /home/me/.conkyrc.original
}

function install_dnf_automatic {
	dnf_install dnf-automatic

	sed -i "s@apply_updates = no@apply_updates = yes@" /etc/dnf/automatic.conf

	systemctl enable --now dnf-automatic.timer
}

function install_exfat {
	dnf_install fuse-exfat
}

function install_fcitx5 {
	dnf_erase fcitx

	dnf_install fcitx5-anthy fcitx5-chinese-addons fcitx5-mozc kasumi
}

function install_fonts {

	#
	# https://fedoramagazine.org/5-great-monospaced-fonts-for-coding-and-the-terminal-in-fedora
	#

	dnf_install adobe-source-code-pro-fonts bitstream-vera-sans-fonts dejavu-sans-mono-fonts levien-inconsolata-fonts mozilla-fira-mono-fonts

	#
	# http://www.makeuseof.com/tag/how-to-get-mac-and-windows-fonts-in-ubuntu-linux
	#

	#
	# Mac
	#

	rm -fr /usr/share/fonts/mac

	mkdir -p /usr/share/fonts/mac

	#
	# http://mirrors/dl.dropbox.com/u/26209128/mac_fonts.tar.gz
	#

	tar fxz data/mac_fonts.tar.gz -C /usr/share/fonts/mac --strip=1

	#
	# Windows
	#

	dnf_install mscore-fonts

	#
	# Cache
	#

	#fc-cache -f
}

function install_heif {

	#
	# https://linuxnightly.com/convert-heif-images-to-jpg-or-png-on-linux
	# https://www.reddit.com/r/Fedora/comments/124jvas/problems_converting_heic_images_fedora_37
	#
	# heif-convert IMG_2270.HEIC IMG_2270.jpg
	#

	dnf_install libheif-freeworld libheif-tools
}

function install_pavucontrol {
	dnf_install pavucontrol

	restore_from_original /usr/share/applications/pavucontrol.desktop

	sed -i "s@Exec=pavucontrol@Exec=env HOME=/home/me/.liferay-device/me pavucontrol@" /usr/share/applications/pavucontrol.desktop
}

function install_pdftk {

	#
	# https://superuser.com/questions/54041/how-to-merge-pdfs-using-imagemagick-resolution-problem
	#

	#
	# Usage: pdftk pdf1.pdf pdf2.pdf cat output temp.pdf
	#

	dnf_install pdftk
}

function install_printer {
	dnf_install system-config-printer

	restore_from_original /usr/share/applications/system-config-printer.desktop

	sed -i "s@Exec=system-config-printer@Exec=sudo system-config-printer@" /usr/share/applications/system-config-printer.desktop

	echo "ALL ALL=NOPASSWD: /usr/bin/system-config-printer" > /etc/sudoers.d/system-config-printer
}

function install_rpm_fusion {
	rpm_install rpmfusion-free-release http://download1.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm
	rpm_install rpmfusion-nonfree-release http://download1.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm
}

function install_terminator {
	dnf_install terminator

	#
	# http://manpages.ubuntu.com/manpages/zesty/en/man5/terminator_config.5.html
	#

	run_as_me mkdir -p /home/me/.config/terminator

	run_as_me cp data/terminator_config /home/me/.config/terminator/config
}

function install_thunar {

	#
	# https://askubuntu.com/questions/1033093/why-has-gnome-search-tool-gone
	#

	dnf_install mate-search-tool nautilus Thunar

	rm -f /usr/share/applications/Thunar-bulk-rename.desktop
	rm -f /usr/share/applications/Thunar-folder-handler.desktop
	rm -f /usr/share/applications/thunar-settings.desktop

	rm -fr /home/me/.config/Thunar

	run_as_me mkdir -p /home/me/.config/Thunar

	run_as_me cp data/thunar_uca.xml /home/me/.config/Thunar/uca.xml

	rm -fr /home/me/.config/xfce4

	run_as_me mkdir -p /home/me/.config/xfce4/xfconf/xfce-perchannel-xml

	run_as_me cp data/thunar.xml /home/me/.config/xfce4/xfconf/xfce-perchannel-xml

	#
	# Reboot to reload Thunar's settings.
	#

}

function install_ulauncher {
	dnf_install ulauncher

	mkdir -p /home/me/.config/autostart

	chattr -i /home/me/.config/autostart

	cp data/ulauncher/ulauncher.desktop /home/me/.config/autostart

	rm -fr /home/me/.config/ulauncher

	run_as_me mkdir -p /home/me/.config/ulauncher

	cp data/ulauncher/settings.json /home/me/.config/ulauncher

	chattr +i /home/me/.config/autostart
}

function install_xsecurelock {
	if [ -e /etc/systemd/system/slock.service ]
	then
		systemctl disable slock.service --now

		rm /etc/systemd/system/slock.service
	fi

	dnf_install xsecurelock

	#
	# https://archived.forum.manjaro.org/t/writing-systemd-service-units/60350/40
	# https://blog.justonepixel.com/geek/2016/05/22/xsecurelock-and-systemd
	# https://forum.archlabslinux.com/t/how-to-lock-and-suspend-when-lid-closed/2065/30
	#

	cp data/xsecurelock.service /etc/systemd/system

	systemctl enable xsecurelock.service
	#systemctl start xsecurelock.service
}

function random_digit {

	#
	# https://www.howtogeek.com/devops/how-to-generate-better-random-numbers-at-the-bash-command-line
	#

	echo $(date +%N | cut -b9-9)
}

function random_letter {

	#
	# https://gist.github.com/earthgecko/3089509
	#

	echo $(cat /dev/urandom | tr -cd 'a-z' | fold -w 32 | head -c 1)
}

function remove_unused_icons {
	rm -f /usr/share/applications/fedora-release-notes.webapp.desktop
}

function swap_caps_and_control {

	#
	# http://sapiengames.com/2014/04/08/swap-control-capslock-keys-linux-openbox
	#

	if [ -e /home/me/.Xmodmap ]
	then
		chattr -i /home/me/.Xmodmap
	fi

	echo "remove Lock = Caps_Lock" > /home/me/.Xmodmap
	echo "remove Control = Control_L" >> /home/me/.Xmodmap
	echo "keysym Control_L = Caps_Lock" >> /home/me/.Xmodmap
	echo "keysym Caps_Lock = Control_L" >> /home/me/.Xmodmap
	echo "add Lock = Caps_Lock" >> /home/me/.Xmodmap
	echo "add Control = Control_L" >> /home/me/.Xmodmap

	chattr +i /home/me/.Xmodmap

	#xmodmap /home/me/.Xmodmap

	chmod 700 /usr/bin/setxkbmap
	chmod 700 /usr/bin/xmodmap

	#
	# https://askubuntu.com/questions/29603/how-do-i-clear-xmodmap-settings
	# https://unix.stackexchange.com/questions/616584/why-is-this-udev-rule-not-triggering
	# https://unix.stackexchange.com/questions/98849/how-can-i-write-a-idempotent-xmodmap
	#

	cp data/swap_caps_and_control /usr/local/bin

	chmod u+x /usr/local/bin/swap_caps_and_control

	echo "ALL ALL=NOPASSWD: /usr/local/bin/swap_caps_and_control" > /etc/sudoers.d/swap_caps_and_control

	#
	# https://unix.stackexchange.com/questions/14854/xrandr-command-not-executed-within-shell-command-called-from-udev-rule
	# https://unix.stackexchange.com/questions/476094/run-a-script-when-bluetooth-device-is-connected
	# https://www.thegeekdiary.com/how-to-run-a-script-when-usb-devices-is-attached-or-removed-using-udev
	#

	rm -f /etc/udev/rules.d/*swapcapsandcontrol*.rules

	echo "ACTION==\"add\", RUN+=\"/bin/sudo /usr/local/bin/swap_caps_and_control\", SUBSYSTEM==\"bluetooth\"" > /etc/udev/rules.d/99-swapcapsandcontrol.rules
	echo "ACTION==\"remove\", RUN+=\"/bin/sudo /usr/local/bin/swap_caps_and_control\", SUBSYSTEM==\"bluetooth\"" >> /etc/udev/rules.d/99-swapcapsandcontrol.rules
	echo "ACTION==\"bind\", ENV{DEVTYPE}==\"usb_device\", RUN+=\"/bin/sudo /usr/local/bin/swap_caps_and_control\", SUBSYSTEM==\"usb\"" >> /etc/udev/rules.d/99-swapcapsandcontrol.rules
	echo "ACTION==\"unbind\", ENV{DEVTYPE}==\"usb_device\", RUN+=\"/bin/sudo /usr/local/bin/swap_caps_and_control\", SUBSYSTEM==\"usb\"" >> /etc/udev/rules.d/99-swapcapsandcontrol.rules

	udevadm control --reload

	#
	# https://unix.stackexchange.com/questions/39370/how-to-reload-udev-rules-without-reboot
	#

	#udevadm control --reload-rules && udevadm trigger
}

function update_packages {
	rm -f /etc/yum.repos.d/skype-stable.repo

	dnf_erase \
		abiword \
		asunder \
		gigolo \
		gnomebaker \
		gnumeric \
		leafpad \
		lxmusic \
		lxterminal \
		midori \
		pidgin \
		pcmanfm \
		osmo \
		sylpheed \
		xpad

	rm -fr /home/me/.config/libfm
	rm -fr /home/me/.config/pcmanfm

	dnf_install \
		NetworkManager-vpnc \
		NetworkManager-vpnc-gnome \
		WoeUSB \
		acpi \
		bat \
		colordiff \
		exa \
		fd-find \
		filezilla \
		ftp \
		fzf \
		genisoimage \
		gh \
		git-all \
		git-delta \
		git-lfs \
		gitk \
		gnome-disk-utility \
		gparted \
		htop \
		jq \
		kdialog \
		kmag \
		livecd-tools \
		lshw \
		maim \
		mmv \
		neovim \
		nmap \
		notification-daemon \
		npm \
		nss-tools \
		ntpstat \
		p7zip \
		p7zip-plugins \
		patch \
		peek \
		perl-Digest-SHA \
		polkit-gnome \
		python2.7 \
		python3-pip \
		ranger \
		remmina \
		ripgrep \
		s3cmd \
		screen \
		simplescreenrecorder \
		speedtest-cli \
		sshpass \
		strawberry \
		subversion \
		syncthing \
		sysstat \
		telnet \
		the_silver_searcher \
		tigervnc \
		tini \
		tmate \
		vifm \
		vim \
		wget \
		worker \
		xautolock \
		xbacklight \
		xclip \
		xfce4-volumed \
		xinput \
		xmodmap \
		xprop \
		xset \
		xsetroot

	dnf -qy update
}

check_fedora_version

install_rpm_fusion

#
# Run the update_packages function three times. For some reason, some packages
# do not get installed until the second time.
#

for i in {1..3}
do
	echo ""
	echo "Update packages, attempt ${i}."
	echo ""

	update_packages
done

customize_bash
customize_cryptsetup
customize_cups
customize_dnf
customize_git
customize_hostname ${@}
customize_hosts
customize_liferay_device
customize_limits
customize_lxdm
customize_notifications
customize_nsswitch
customize_nvidia
customize_openbox
customize_pwquality
customize_screensaver
customize_shutdown
customize_ssh
customize_sysctl
customize_systemd_udev_settle
customize_time_zone
customize_vi
customize_wifi
customize_xdg_settings
customize_xinput
customize_xrandr ${@}
disable_firewall
disable_selinux
install_autokey
install_battery_notification
install_bluetooth
install_chrony
install_conky
install_dnf_automatic
install_exfat
install_fcitx5
install_fonts
install_heif
install_pavucontrol
install_pdftk
install_printer
install_terminator
install_thunar
install_ulauncher
install_xsecurelock
remove_unused_icons
swap_caps_and_control

customize_login ${@}