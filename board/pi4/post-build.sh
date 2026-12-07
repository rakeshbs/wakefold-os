#!/bin/sh
set -eu
target=$1
# A missing depmod compression backend silently produces an empty index.
for module in brcmfmac cfg80211 vc4; do
    if ! grep -Eq "/$module[.]ko([.]xz)?:" "$target"/lib/modules/*/modules.dep; then
        echo "Missing $module in the kernel module index. Check host kmod XZ support." >&2
        exit 1
    fi
done
install -d "$target/data" "$target/etc/wakefold"
# NetworkManager writes DNS updates here via its internal resolver.
ln -snf /run/NetworkManager/resolv.conf "$target/etc/resolv.conf"
ln -snf /usr/lib/systemd/system/NetworkManager.service \
    "$target/etc/systemd/system/multi-user.target.wants/NetworkManager.service"
