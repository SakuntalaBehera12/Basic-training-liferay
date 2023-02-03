#!/bin/bash

#
# https://cloud.google.com/sdk/docs/install#installation_instructions
#

download https://dl.google.com/dl/cloudsdk/channels/rapid/downloads/google-cloud-cli-416.0.0-linux-x86_64.tar.gz

tar -xf google-cloud-cli-416.0.0-linux-x86.tar.gz

./google-cloud-sdk/install.sh && ./google-cloud-sdk/bin/gcloud init