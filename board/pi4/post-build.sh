#!/bin/sh
set -eu
target=$1
install -d "$target/data" "$target/etc/wakefold"
# NetworkManager writes DNS updates here via its internal resolver.
ln -snf /run/NetworkManager/resolv.conf "$target/etc/resolv.conf"
ln -snf /usr/lib/systemd/system/NetworkManager.service \
    "$target/etc/systemd/system/multi-user.target.wants/NetworkManager.service"
