#!/bin/bash

# this will make the update not to happen if any of the intermediate
# steps fail
set -e

CLOUD_INFO_DIR="$1"

# Get variables from the .env to the environment
SCRIPT_DIR=$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")
if [ -f "$SCRIPT_DIR/../.env" ]; then
	set -o allexport
	# shellcheck source=/dev/null
	source "$SCRIPT_DIR/../.env" set
	set +o allexport
fi

# expects S3_URL, AWS_ACCESS_KEY, AWS_SECRET_KEY and S3_BUCKET available in the env
export RCLONE_S3_PROVIDER=Other
export RCLONE_S3_ENDPOINT="$S3_URL"
export RCLONE_CONFIG_REMOTE_TYPE=s3
export RCLONE_CONFIG_REMOTE_ENV_AUTH=true

DIR="$(mktemp -d)"
chmod 755 "$DIR"

rclone copy "remote:$S3_BUCKET" "$DIR"
rsync -a --delete-after "$DIR/" "$CLOUD_INFO_DIR"

rm -rf "$DIR"
