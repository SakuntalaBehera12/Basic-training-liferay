#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

rm -fr /opt/ngrok

download https://bin.equinox.io/c/bNyj1mQVY4c/ngrok-v3-stable-linux-amd64.tgz

tar xvzf ${SEEDER_CACHE_DIR}/ngrok-v3-stable-linux-amd64.tgz -C /opt