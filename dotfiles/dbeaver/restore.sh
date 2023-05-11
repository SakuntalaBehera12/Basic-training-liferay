#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

rpm_install dbeaver-ce https://dbeaver.io/files/dbeaver-ce-latest-stable.x86_64.rpm
