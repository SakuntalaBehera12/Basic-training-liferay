#!/bin/bash

find . -type d -print0 |
while IFS= read -r -d '' dir_name
do
	chmod 775 "${dir_name}"
done

find . -type f -name "*.sh" -print0 |
while IFS= read -r -d '' file_name
do
	chmod 744 "${file_name}"
done