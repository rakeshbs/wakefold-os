#!/bin/sh
# Build on an x86-64 or AArch64 Linux host with a case-sensitive filesystem.
set -eu
repo=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
work=${WAKEFOLD_BUILD_DIR:-"$repo/build"}
dist=${WAKEFOLD_DIST_DIR:-"$repo/dist"}
version=2025.02.20
digest=fa79fa606387b3d485a6cfd30eb2302b2cc30775ffb668f2a1269ff4c9674b6b
mkdir -p "$work" "$dist"
work=$(cd "$work" && pwd)
dist=$(cd "$dist" && pwd)
src=$work/buildroot-$version
out=$work/out
if [ ! -d "$src" ]; then
    archive=$work/buildroot-$version.tar.xz
    curl --fail --location --retry 3 --output "$archive" \
        "https://buildroot.org/downloads/buildroot-$version.tar.xz"
    printf '%s  %s\n' "$digest" "$archive" | sha256sum -c -
    staging=$(mktemp -d "$work/.extract.XXXXXX")
    trap 'rm -rf "$staging"' EXIT
    tar -xJf "$archive" -C "$staging"
    mv "$staging/buildroot-$version" "$src"
    rmdir "$staging"
    trap - EXIT
fi
make -C "$src" BR2_EXTERNAL="$repo" O="$out" wakefold_pi4_defconfig
make -C "$out" BR2_PRIMARY_SITE=https://sources.buildroot.net
name=wakefold-os-pi4.img.xz
tmp=$(mktemp "$dist/.image.XXXXXX")
trap 'rm -f "$tmp"' EXIT
xz -T0 -3 -c "$out/images/sdcard.img" > "$tmp"
xz -t "$tmp"
chmod 644 "$tmp"
mv "$tmp" "$dist/$name"
(cd "$dist" && sha256sum "$name" > "$name.sha256")
printf 'Raspberry Pi 4 image: %s/%s\n' "$dist" "$name"
