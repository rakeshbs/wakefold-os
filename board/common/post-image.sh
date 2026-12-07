#!/bin/sh
set -eu
boards=$BR2_EXTERNAL_WAKEFOLD_PATH/board
config=$BUILD_DIR/wakefold-genimage.cfg
cat "$boards/$2/boot.cfg" "$boards/common/partitions.cfg" > "$config"
exec support/scripts/genimage.sh "$1" -c "$config"
