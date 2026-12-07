#!/bin/sh
set -eu
target=$1
install -d "$target/data" "$target/etc/wakefold"
