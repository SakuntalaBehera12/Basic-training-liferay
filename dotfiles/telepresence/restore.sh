#!/bin/bash

cd $(dirname "${0}")

source ../_common.sh

#
# https://www.telepresence.io/docs/latest/quick-start/
#

function main {
    curl -fL https://app.getambassador.io/download/tel2/linux/amd64/latest/telepresence

    cp telepresence /usr/local/bin

    chmod a+x /usr/local/bin/telepresence
}

main