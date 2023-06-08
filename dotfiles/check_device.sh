#!/bin/bash

function test_luks_passphrase {
	local default_luks_passphrase="madeofdust"
	local default_luks_device="$(lsblk -lo PATH,FSTYPE | grep crypto_LUKS | awk '{print $1}')"

	if printf "${default_luks_passphrase}" | sudo cryptsetup luksOpen --disable-external-tokens --test-passphrase ${default_luks_device}
	then
		notify-send -t 0 -u critical "Security Compliance" "Change the default hard drive encryption password with Terminator. Your computer will automatically reboot in 10 minutes until it boots up cleanly without a security issue."

		echo "" >> /tmp/liferay-motd
		echo "Change the default hard drive encryption password with the shell command:" >> /tmp/liferay-motd
		echo "" >> /tmp/liferay-motd
		echo "    sudo cryptsetup luksChangeKey ${default_luks_device}" >> /tmp/liferay-motd

		sudo shutdown --reboot +10
	fi
}

function test_user_password {
	local default_user_password="madeofdust"

	if printf "${default_user_password}" | su - me -c "echo" > /dev/null 2>&1
	then
		notify-send -t 0 -u critical "Security Compliance" "Change the default user password with Terminator. Your computer will automatically reboot in 10 minutes until it boots up cleanly without a security issue."

		echo "" >> /tmp/liferay-motd
		echo "Change the default user password with the shell command:" >> /tmp/liferay-motd
		echo "" >> /tmp/liferay-motd
		echo "    passwd" >> /tmp/liferay-motd

		sudo shutdown --reboot +10
	fi
}

function main {
	rm -f /tmp/liferay-motd

	test_luks_passphrase
	test_user_password
}

main