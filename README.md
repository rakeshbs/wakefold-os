# Wakefold OS

A 64-bit Buildroot image for Raspberry Pi 4 Model B with a local HDMI shell.

## Boot a Pi

1. In Raspberry Pi Imager, choose **Use custom** and select `dist/wakefold-os-pi4.img.xz`. Select the intended microSD card and write it. Writing the image replaces the contents of that card.
2. With the Pi powered off, insert the card, attach a USB keyboard and connect your monitor to HDMI0 (the micro-HDMI port closest to the USB-C power connector). Power on.
3. At the monitor, set a password for the local administrator. Log in as `root` with that password.

The card has a FAT firmware partition, a read-only SquashFS system and a 128 MiB ext4 data partition. The data partition holds changes to `/etc` and `/var` and the administrator's home.

## Build

Use an unprivileged account on x86-64 or AArch64 Linux with a case-sensitive build filesystem. On Debian, install the host tools and run the build from this checkout.

```sh
sudo apt-get install build-essential bc bison ca-certificates cpio curl file flex git libncurses-dev libssl-dev patch perl python3 rsync unzip wget xz-utils
./build.sh
```

The script pins Buildroot 2025.02.20 and verifies its source archive. Buildroot checks the hashes of the cross-toolchain, Pi kernel, firmware and package sources. Build output and downloads are cached under `build/`. On macOS, run the script inside a Linux VM and put `WAKEFOLD_BUILD_DIR` on the VM's Linux disk. Set `WAKEFOLD_DIST_DIR` to choose where to write the compressed image and checksum.

Verify the downloaded or copied image before flashing. On macOS, run `cd dist && shasum -a 256 -c wakefold-os-pi4.img.xz.sha256`. On Linux, use `sha256sum -c` in that directory.
