#!/bin/sh
# Build on an x86-64 or AArch64 Linux host with a case-sensitive filesystem.
set -eu
repo=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
work=${WAKEFOLD_BUILD_DIR:-"$repo/build"}
dist=${WAKEFOLD_DIST_DIR:-"$repo/dist"}
version=2025.02.20
digest=fa79fa606387b3d485a6cfd30eb2302b2cc30775ffb668f2a1269ff4c9674b6b
board=${1-pi4}
case "$board" in
    pi2|pi3|pi4) ;;
    *) echo "Usage: $0 [pi2|pi3|pi4]" >&2; exit 2 ;;
esac
if [ "$#" -gt 1 ]; then
    echo "Usage: $0 [pi2|pi3|pi4]" >&2
    exit 2
fi
mkdir -p "$work" "$dist"
work=$(cd "$work" && pwd)
dist=$(cd "$dist" && pwd)
src=$work/buildroot-$version
# Keep the original Pi 4 cache location for existing builds.
case "$board" in
    pi4) out=$work/out ;;
    *) out=$work/out-$board ;;
esac
(
    flock -x 9
    if [ ! -d "$src" ]; then
        staging=$(mktemp -d "$work/.extract.XXXXXX")
        trap 'rm -rf "$staging"' EXIT
        archive=$staging/buildroot-$version.tar.xz
        curl --fail --location --retry 3 --output "$archive" \
            "https://buildroot.org/downloads/buildroot-$version.tar.xz"
        printf '%s  %s\n' "$digest" "$archive" | sha256sum -c -
        tar -xJf "$archive" -C "$staging"
        mv "$staging/buildroot-$version" "$src"
    fi
) 9>"$work/.buildroot.lock"
exec 9>"$out.lock"
flock -x 9
make -C "$src" BR2_EXTERNAL="$repo" O="$out" "wakefold_${board}_defconfig"
make -C "$out" BR2_PRIMARY_SITE=https://sources.buildroot.net
name=wakefold-os-$board.img.xz
tmp=$(mktemp -d "$dist/.image.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
xz -T0 -3 -c "$out/images/sdcard.img" > "$tmp/$name"
xz -t "$tmp/$name"
(cd "$tmp" && sha256sum "$name" > "$name.sha256")
chmod 644 "$tmp/$name" "$tmp/$name.sha256"
mv "$tmp/$name" "$tmp/$name.sha256" "$dist/"
printf 'Image: %s/%s\n' "$dist" "$name"
