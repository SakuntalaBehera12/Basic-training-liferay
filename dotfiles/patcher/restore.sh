#!/bin/bash

mkdir -p /usr/local/patcher

cp -a data/* /usr/local/patcher

ln -fs /usr/local/patcher/patcher.sh /usr/local/bin/patcher