# Wakefold OS

Buildroot images for Raspberry Pi 2, 3 and 4 with a local HDMI shell, root SSH access, Ethernet over DHCP and terminal-based Wi-Fi setup.

Choose the image for your board.

- **Pi 2 Model B** (revisions 1.1, 1.2 and 1.3) uses `wakefold-os-pi2.img.xz`. The 32-bit ARMv7 image covers both processor generations. Use the Ethernet port or plug in an RTL8187/RTL8187B USB Wi-Fi adapter.
- **Pi 3 Model B, B+ and A+** use `wakefold-os-pi3.img.xz`. This 64-bit image includes onboard Wi-Fi firmware. The B and B+ also have built-in Ethernet.
- **Pi 4 Model B** uses `wakefold-os-pi4.img.xz`. This 64-bit image supports onboard Ethernet and Wi-Fi.

## Boot a Pi

1. In Raspberry Pi Imager, choose **Use custom** and select the matching `.img.xz` file from `dist/`. Select the intended microSD card and write it. Writing the image replaces the contents of that card.
2. With the Pi powered off, insert the card, attach a USB keyboard and connect your monitor. Use the full-size HDMI port on Pi 2 or Pi 3, or HDMI0 on Pi 4 (the micro-HDMI port closest to USB-C power). Plug in Ethernet if desired and power on.
3. At the monitor, set a password for the local administrator. Log in as `root` with that password.
4. Enter your two-letter Wi-Fi country code. In the terminal menu, select your network, choose **Activate**, and enter the Wi-Fi password. Exit with **Quit** or **Esc** to see interface addresses and the shell. Ethernet uses DHCP when connected. To go straight to the shell, press Enter at the country prompt and answer `n` at the menu prompt.

Run `wakefold-setup` to reopen setup, `nmtui` to edit saved connections, or `nmcli device status` to inspect both interfaces. Verify the Pi rejoins your network after `reboot`.

The card has a 64 MiB FAT boot partition and one ext4 root partition for Wakefold OS and its persistent files, including `/data`, `/etc`, `/var` and the administrator's home. On first boot the root partition and filesystem expand to fill the rest of the card. Allow extra time for this first startup.

## Connect over SSH

Set the root password on the Pi's monitor at first boot. Dropbear then accepts SSH connections on port 22 over Ethernet or Wi-Fi. Run `ip -4 addr` on the Pi to find its address. For example, if its address is `192.168.1.42`, run this on your computer and enter the same root password when prompted.

```sh
ssh root@192.168.1.42
```

Each freshly flashed card generates its own SSH host key. The key persists across reboots. After connecting, you can run `wakefold-setup` if you need to change the network settings.

## Build

Use an unprivileged account on x86-64 or AArch64 Linux with a case-sensitive build filesystem. On Debian, install the host tools and run the build from this checkout.

```sh
sudo apt-get install build-essential bc bison ca-certificates cpio curl file flex git libncurses-dev libssl-dev patch perl python3 rsync unzip util-linux wget xz-utils
./build.sh pi2
./build.sh pi3
./build.sh pi4
```

Run only the command for the board you need. With no argument, `./build.sh` builds the Pi 4 image. Each target has its own output directory and shares the source download cache.

The script pins Buildroot 2025.02.20 and verifies its source archive. Buildroot checks the hashes of the cross-toolchain, Pi kernel, firmware and package sources. Build output and downloads are cached under `build/`. On macOS, run the script inside a Linux VM and put `WAKEFOLD_BUILD_DIR` on the VM's Linux disk. Set `WAKEFOLD_DIST_DIR` to choose where to write the compressed image and checksum.

Verify the downloaded or copied image before flashing. For example, to verify a Pi 2 image on macOS, run `cd dist && shasum -a 256 -c wakefold-os-pi2.img.xz.sha256`. On Linux, use `sha256sum -c` with the matching checksum file.

## Boot test

Install `expect`, `mtools`, `openssh-client` and `qemu-system-arm` on Debian. Run the test for the image you built.

```sh
tests/boot.exp build/out-pi2/images pi2
tests/boot.exp build/out-pi3/images pi3
tests/boot.exp build/out/images pi4
```

The test checks the Pi firmware files on the card, then boots the shipped kernel and a disposable copy of the image on QEMU's ARM virt machine. It checks first-boot root expansion on an 8 GB card for Pi 2, 16 GB for Pi 3 and 32 GB for Pi 4. It sets a temporary root password, opens the network menu, loads the wireless driver, checks Ethernet DHCP, saves a Wi-Fi profile and verifies persistence after a reboot. It also logs in as root over SSH before and after the reboot using the console password and the same pinned host key. Use a physical Pi to verify HDMI, the USB keyboard, the board's Ethernet port and association with your access point.
