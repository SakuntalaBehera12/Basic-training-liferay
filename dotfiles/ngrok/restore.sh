#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

rm -fr /opt/ngrok

download https://bin.equinox.io/c/bNyj1mQVY4c/ngrok-v3-stable-linux-amd64.tgz ngrok-bNyj1mQVY4c.tgz

tar fxz ${SEEDER_CACHE_DIR}/ngrok-bNyj1mQVY4c.tgz -C /opt